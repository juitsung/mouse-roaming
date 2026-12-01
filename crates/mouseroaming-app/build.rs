fn main() {
    #[cfg(windows)]
    windows_resources::embed();
}

#[cfg(windows)]
mod windows_resources {
    use std::env;
    use std::fs;
    use std::path::{Path, PathBuf};
    use std::process::Command;

    pub fn embed() {
        println!("cargo:rerun-if-changed=build.rs");
        println!("cargo:rerun-if-changed=icon.rc");
        println!("cargo:rerun-if-changed=icon.res");
        println!("cargo:rerun-if-changed=../../assets/icon.ico");
        println!("cargo:rerun-if-env-changed=CARGO_PKG_VERSION");

        let manifest_dir = PathBuf::from(env::var("CARGO_MANIFEST_DIR").unwrap());
        let out_dir = PathBuf::from(env::var("OUT_DIR").unwrap());
        let icon_path = manifest_dir
            .join("..")
            .join("..")
            .join("assets")
            .join("icon.ico");

        if let Some(rc_exe) = find_rc_exe() {
            if let Ok(res_path) = compile_version_and_icon(&rc_exe, &out_dir, &icon_path) {
                println!("cargo:rustc-link-arg={}", res_path.display());
                return;
            }
        }

        // Fallback to precompiled icon.res if Windows SDK rc.exe is unavailable
        let static_res = manifest_dir.join("icon.res");
        if static_res.exists() {
            println!("cargo:rustc-link-arg={}", static_res.display());
        }
    }

    fn compile_version_and_icon(
        rc_exe: &Path,
        out_dir: &Path,
        icon_path: &Path,
    ) -> Result<PathBuf, String> {
        let version_str = env::var("CARGO_PKG_VERSION").unwrap_or_else(|_| "0.2.0".to_string());
        let (major, minor, patch) = parse_semver(&version_str);
        let icon_escaped = icon_path
            .canonicalize()
            .unwrap_or_else(|_| icon_path.to_path_buf())
            .to_string_lossy()
            // Strip Windows verbatim prefix \\?\ because rc.exe does not accept it
            .trim_start_matches(r"\\?\")
            .replace('\\', "\\\\");

        let rc_content = format!(
            r#"1 ICON "{icon_escaped}"

1 VERSIONINFO
FILEVERSION {major},{minor},{patch},0
PRODUCTVERSION {major},{minor},{patch},0
FILEFLAGSMASK 0x3fL
FILEFLAGS 0x0L
FILEOS 0x40004L
FILETYPE 0x1L
FILESUBTYPE 0x0L
BEGIN
    BLOCK "StringFileInfo"
    BEGIN
        BLOCK "040904B0"
        BEGIN
            VALUE "CompanyName", "MouseRoaming\0"
            VALUE "FileDescription", "MouseRoaming - Cross-Platform Mouse, Keyboard & Clipboard Sharing\0"
            VALUE "FileVersion", "{version_str}.0\0"
            VALUE "InternalName", "mouseroaming\0"
            VALUE "LegalCopyright", "Copyright (c) MouseRoaming Contributors (MIT License)\0"
            VALUE "OriginalFilename", "mouseroaming.exe\0"
            VALUE "ProductName", "MouseRoaming\0"
            VALUE "ProductVersion", "{version_str}\0"
        END
    END
    BLOCK "VarFileInfo"
    BEGIN
        VALUE "Translation", 0x0409, 1200
    END
END
"#
        );

        let rc_path = out_dir.join("mouseroaming.rc");
        let res_path = out_dir.join("mouseroaming.res");
        fs::write(&rc_path, rc_content).map_err(|e| format!("write rc failed: {e}"))?;

        let status = Command::new(rc_exe)
            .arg("/nologo")
            .arg("/fo")
            .arg(&res_path)
            .arg(&rc_path)
            .status()
            .map_err(|e| format!("spawn rc.exe failed: {e}"))?;

        if !status.success() {
            return Err(format!("rc.exe exited with {status}"));
        }

        Ok(res_path)
    }

    fn parse_semver(v: &str) -> (u16, u16, u16) {
        let core = v.split('-').next().unwrap_or(v);
        let mut parts = core.split('.');
        let major = parts.next().and_then(|s| s.parse().ok()).unwrap_or(0);
        let minor = parts.next().and_then(|s| s.parse().ok()).unwrap_or(0);
        let patch = parts.next().and_then(|s| s.parse().ok()).unwrap_or(0);
        (major, minor, patch)
    }

    fn find_rc_exe() -> Option<PathBuf> {
        // 1. Check PATH directly
        if let Ok(output) = Command::new("where").arg("rc.exe").output() {
            if output.status.success() {
                if let Some(first) = String::from_utf8_lossy(&output.stdout).lines().next() {
                    let p = PathBuf::from(first.trim());
                    if p.is_file() {
                        return Some(p);
                    }
                }
            }
        }

        // 2. Search standard Windows Kits 10 bin directories (newest SDK first)
        let kits_roots = [
            PathBuf::from(r"C:\Program Files (x86)\Windows Kits\10\bin"),
            PathBuf::from(r"C:\Program Files\Windows Kits\10\bin"),
        ];
        let arch = match env::var("CARGO_CFG_TARGET_ARCH").as_deref() {
            Ok("x86") => "x86",
            Ok("aarch64") => "arm64",
            _ => "x64",
        };

        let mut candidates: Vec<PathBuf> = Vec::new();
        for root in &kits_roots {
            if let Ok(entries) = fs::read_dir(root) {
                for entry in entries.flatten() {
                    let rc = entry.path().join(arch).join("rc.exe");
                    if rc.is_file() {
                        candidates.push(rc);
                    }
                }
            }
            let direct = root.join(arch).join("rc.exe");
            if direct.is_file() {
                candidates.push(direct);
            }
        }

        candidates.sort();
        candidates.pop()
    }
}
