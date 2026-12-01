#![windows_subsystem = "windows"]

mod gui;
mod os_icons;
mod tray;

use anyhow::Result;
use clap::{Parser, ValueEnum};
use mouseroaming_core::engine::EngineOptions;
use mouseroaming_core::{AppConfig, AppRole, MouseRoamingEngine};
use mouseroaming_os::create_native_backend;
use std::path::PathBuf;
use tracing::{info, warn};

#[derive(Debug, Clone, Copy, ValueEnum)]
enum CliRole {
    Server,
    Client,
}

#[derive(Debug, Parser)]
#[command(
    name = "mouseroaming",
    version,
    about = "MouseRoaming — 跨 Windows / macOS 區域網路滑鼠鍵盤與剪貼簿共享系統"
)]
struct Args {
    /// Run without opening the GUI window (CLI/daemon mode)
    #[arg(long)]
    headless: bool,

    /// Start minimized in the system tray / menu bar (used for OS auto-start)
    #[arg(long)]
    minimized: bool,

    /// Override role (server or client)
    #[arg(long, value_enum)]
    role: Option<CliRole>,

    /// Override Server listen port
    #[arg(long)]
    port: Option<u16>,

    /// Override Client target address (e.g. 192.168.1.10:24850)
    #[arg(long)]
    connect: Option<String>,

    /// Optional shared pairing token
    #[arg(long)]
    token: Option<String>,

    /// Custom configuration directory
    #[arg(long)]
    config_dir: Option<PathBuf>,

    /// Disable mDNS LAN discovery
    #[arg(long)]
    no_mdns: bool,
}

fn main() -> Result<()> {
    #[cfg(target_os = "windows")]
    unsafe {
        // If launched from an existing terminal, attach to parent console so CLI flags work
        extern "system" {
            fn AttachConsole(dwProcessId: u32) -> i32;
        }
        AttachConsole(u32::MAX);
    }

    tracing_subscriber::fmt()
        .with_env_filter(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| tracing_subscriber::EnvFilter::new("info")),
        )
        .init();

    let args = Args::parse();

    // Hold a named Windows mutex so the Windows installer/uninstaller (Inno Setup AppMutex)
    // can reliably detect a running MouseRoaming process.
    #[cfg(target_os = "windows")]
    let _instance_mutex = WindowsAppMutex::acquire("MouseRoamingAppMutex");

    let config_dir = args
        .config_dir
        .unwrap_or_else(AppConfig::default_config_dir);
    let mut config = AppConfig::load_or_default(&config_dir);

    if let Some(role) = args.role {
        config.role = match role {
            CliRole::Server => AppRole::Server,
            CliRole::Client => AppRole::Client,
        };
    }
    if let Some(port) = args.port {
        config.listen_port = port;
    }
    if let Some(addr) = args.connect {
        config.connect_address = addr;
        config.role = AppRole::Client;
    }
    if let Some(token) = args.token {
        config.pairing_token = token;
    }

    let rt = tokio::runtime::Builder::new_multi_thread()
        .enable_all()
        .build()?;

    let backend = create_native_backend()?;
    let options = EngineOptions {
        config_dir: config_dir.clone(),
        enable_mdns: !args.no_mdns,
        ..EngineOptions::default()
    };

    if args.headless {
        config.auto_start_service = true;
        let handle = MouseRoamingEngine::spawn(rt.handle(), backend, config, options)?;
        info!("MouseRoaming running in headless mode. Press Ctrl+C to exit.");
        rt.block_on(async {
            let _ = tokio::signal::ctrl_c().await;
            info!("Shutting down MouseRoaming...");
            handle.shutdown();
            tokio::time::sleep(std::time::Duration::from_millis(200)).await;
        });
        return Ok(());
    }

    let start_minimized = args.minimized || config.start_minimized;
    let handle = MouseRoamingEngine::spawn(rt.handle(), backend, config, options)?;

    let app_tray = match tray::AppTray::try_new() {
        Ok(t) => Some(t),
        Err(e) => {
            warn!("System tray unavailable: {e}");
            None
        }
    };

    // Only honor start_minimized when a system tray icon is available so the user can reopen it
    let start_hidden = start_minimized && app_tray.is_some();

    let mut viewport = eframe::egui::ViewportBuilder::default()
        .with_title("MouseRoaming — 跨 Windows / macOS 滑鼠共享")
        .with_inner_size([820.0, 640.0])
        .with_min_inner_size([680.0, 520.0])
        .with_visible(!start_hidden);

    if let Ok(icon_data) = eframe::icon_data::from_png_bytes(include_bytes!("../../../assets/icon.png")) {
        viewport = viewport.with_icon(icon_data);
    }

    let native_options = eframe::NativeOptions {
        viewport,
        ..Default::default()
    };

    let engine_for_exit = handle.clone();
    eframe::run_native(
        "MouseRoaming",
        native_options,
        Box::new(move |cc| {
            Ok(Box::new(gui::MouseRoamingGui::new(
                cc,
                handle,
                app_tray,
                !start_hidden,
            )))
        }),
    )
    .map_err(|e| anyhow::anyhow!("eframe error: {e}"))?;

    engine_for_exit.shutdown();
    Ok(())
}

#[cfg(target_os = "windows")]
struct WindowsAppMutex(*mut std::ffi::c_void);

#[cfg(target_os = "windows")]
impl WindowsAppMutex {
    fn acquire(name: &str) -> Option<Self> {
        use std::ffi::c_void;
        use std::iter::once;

        extern "system" {
            fn CreateMutexW(
                lp_mutex_attributes: *const c_void,
                b_initial_owner: i32,
                lp_name: *const u16,
            ) -> *mut c_void;
        }

        let wide: Vec<u16> = name.encode_utf16().chain(once(0)).collect();
        // Safety: wide is null-terminated UTF-16 and we only keep the returned OS handle.
        let handle = unsafe { CreateMutexW(std::ptr::null(), 0, wide.as_ptr()) };
        if handle.is_null() {
            None
        } else {
            Some(Self(handle))
        }
    }
}

#[cfg(target_os = "windows")]
impl Drop for WindowsAppMutex {
    fn drop(&mut self) {
        use std::ffi::c_void;

        extern "system" {
            fn CloseHandle(h_object: *mut c_void) -> i32;
        }

        unsafe {
            CloseHandle(self.0);
        }
    }
}
