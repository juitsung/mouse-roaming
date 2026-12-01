; MouseRoaming Windows Installer Script (Inno Setup 6)
; Build via: scripts\build-windows-installer.ps1
; Or directly: ISCC.exe /DMyAppVersion=0.2.0 installer\windows\mouseroaming.iss

#ifndef MyAppVersion
  #define MyAppVersion "0.2.0"
#endif

#ifndef MyAppDisplayVersion
  #define MyAppDisplayVersion MyAppVersion
#endif

#ifndef RepoRoot
  #define RepoRoot "..\.."
#endif

#ifndef MyAppExePath
  #define MyAppExePath RepoRoot + "\target\release\mouseroaming.exe"
#endif

#define MyAppName "MouseRoaming"
#define MyAppPublisher "MouseRoaming Contributors"
#define MyAppURL "https://github.com/juitsung/mouse-roaming"
#define MyAppExeName "mouseroaming.exe"
#define MyAppMutexName "MouseRoamingAppMutex"
#define MyFirewallRuleName "MouseRoaming"

[Setup]
; Static GUID ensures smooth in-place upgrades and clean Windows Apps & Features entry
AppId={{7B6E8F92-4C31-4D87-A923-9E2E5F3088A1}}
AppName={#MyAppName}
AppVersion={#MyAppDisplayVersion}
AppVerName={#MyAppName} {#MyAppDisplayVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases
VersionInfoVersion={#MyAppVersion}.0
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppDisplayVersion}
VersionInfoDescription={#MyAppName} Windows Setup
VersionInfoCopyright=Copyright (c) {#MyAppPublisher} (MIT License)

DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
AllowNoIcons=yes
DisableProgramGroupPage=auto
LicenseFile={#RepoRoot}\LICENSE

OutputDir={#RepoRoot}\dist
OutputBaseFilename=MouseRoaming-Setup-{#MyAppDisplayVersion}-x64
SetupIconFile={#RepoRoot}\assets\icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}

WizardStyle=modern
WizardImageFile=assets\wizard-sidebar.bmp
WizardSmallImageFile=assets\wizard-small.bmp
WizardImageStretch=yes

Compression=lzma2/max
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0

; Default to per-machine admin install (enables Windows Firewall rule configuration),
; while allowing users without admin privileges to choose per-user install in dialog.
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog

CloseApplications=yes
RestartApplications=no
ShowLanguageDialog=auto

[Languages]
Name: "zh_tw"; MessagesFile: "compiler:Default.isl,languages\ChineseTraditional.isl"
Name: "zh_cn"; MessagesFile: "compiler:Default.isl,languages\ChineseSimplified.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
; Traditional Chinese
zh_tw.GroupShortcuts=捷徑：
zh_tw.GroupSystem=系統整合與網路：
zh_tw.TaskDesktopIcon=建立桌面捷徑(&D)
zh_tw.TaskAutoStart=Windows 登入時自動啟動並常駐系統匣(&S)
zh_tw.TaskFirewall=新增 Windows 防火牆放行規則（允許區域網路鍵鼠漫遊與 mDNS 自動探索）(&F)
zh_tw.StatusAddingFirewall=正在設定 Windows 防火牆放行規則...
zh_tw.LaunchAfterInstall=立即啟動 {#MyAppName}
zh_tw.ConfirmRemoveUserData=是否同時移除 {#MyAppName} 的個人設定檔與 TLS 安全憑證？%n%n路徑：%1%n%n若您打算之後重新安裝並保留既有配對與螢幕排列設定，請選擇「否」。

; Simplified Chinese
zh_cn.GroupShortcuts=快捷方式：
zh_cn.GroupSystem=系统集成与网络：
zh_cn.TaskDesktopIcon=创建桌面快捷方式(&D)
zh_cn.TaskAutoStart=Windows 登录时自动启动并常驻系统托盘(&S)
zh_cn.TaskFirewall=添加 Windows 防火墙放行规则（允许局域网键鼠漫游与 mDNS 自动发现）(&F)
zh_cn.StatusAddingFirewall=正在配置 Windows 防火墙放行规则...
zh_cn.LaunchAfterInstall=立即启动 {#MyAppName}
zh_cn.ConfirmRemoveUserData=是否同时移除 {#MyAppName} 的个人配置文件与 TLS 安全证书？%n%n路径：%1%n%n如果您打算稍后重新安装并保留现有配对与屏幕排列设置，请选择“否”。

; English
en.GroupShortcuts=Shortcuts:
en.GroupSystem=System Integration & Networking:
en.TaskDesktopIcon=Create a &desktop shortcut
en.TaskAutoStart=&Start automatically on Windows sign-in (minimized to system tray)
en.TaskFirewall=Add Windows &Firewall allow rule (LAN roaming & mDNS discovery)
en.StatusAddingFirewall=Configuring Windows Defender Firewall rule...
en.LaunchAfterInstall=Launch {#MyAppName} now
en.ConfirmRemoveUserData=Do you also want to remove {#MyAppName} user configuration and TLS certificates?%n%nPath: %1%n%nChoose No if you plan to reinstall later and keep your saved pairings and screen topology.

[Tasks]
Name: "desktopicon"; Description: "{cm:TaskDesktopIcon}"; GroupDescription: "{cm:GroupShortcuts}"
Name: "autostart"; Description: "{cm:TaskAutoStart}"; GroupDescription: "{cm:GroupSystem}"
Name: "firewall"; Description: "{cm:TaskFirewall}"; GroupDescription: "{cm:GroupSystem}"; Check: IsAdminInstallMode

[Files]
Source: "{#MyAppExePath}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\README.zh-CN.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\README.en.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RepoRoot}\CHANGELOG.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Comment: "MouseRoaming Cross-Platform Mouse, Keyboard & Clipboard Sharing"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
; Optional Windows sign-in auto-start (launches minimized directly into the system tray).
; Root: HKA automatically targets HKLM in admin mode and HKCU in per-user mode.
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "{#MyAppName}"; ValueData: """{app}\{#MyAppExeName}"" --minimized"; Flags: uninsdeletevalue; Tasks: autostart

[Run]
; Remove any previous rule with the same name first to keep upgrades idempotent
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""{#MyFirewallRuleName}"""; Flags: runhidden waituntilterminated; Tasks: firewall; Check: IsAdminInstallMode
; Add inbound allow rule scoped to the installed binary on Private & Domain networks (covers TCP 24850 / custom port & UDP 5353 mDNS)
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""{#MyFirewallRuleName}"" dir=in action=allow program=""{app}\{#MyAppExeName}"" enable=yes profile=private,domain description=""Allow MouseRoaming incoming LAN/TLS and mDNS discovery traffic"""; StatusMsg: "{cm:StatusAddingFirewall}"; Flags: runhidden waituntilterminated; Tasks: firewall; Check: IsAdminInstallMode
; Offer to launch MouseRoaming after installation finishes (under the interactive user token)
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchAfterInstall}"; Flags: nowait postinstall skipifsilent runasoriginaluser

[UninstallRun]
; Remove Windows Firewall rule cleanly when uninstalling
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""{#MyFirewallRuleName}"""; RunOnceId: "RemoveMouseRoamingFirewall"; Flags: runhidden waituntilterminated; Check: IsAdminInstallMode

[Code]
procedure StopRunningMouseRoaming();
var
  ResultCode: Integer;
begin
  // MouseRoaming minimizes to the system tray on WM_CLOSE, so gracefully terminate any running
  // instance before upgrading or uninstalling to prevent locked executable errors.
  if CheckForMutexes('{#MyAppMutexName}') then
  begin
    Exec(ExpandConstant('{sys}\taskkill.exe'), '/IM {#MyAppExeName} /F', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    Sleep(350);
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  StopRunningMouseRoaming();
  Result := '';
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  ConfigRoot: String;
  OrgRoot: String;
  PromptMsg: String;
begin
  if CurUninstallStep = usUninstall then
  begin
    StopRunningMouseRoaming();
    // Ensure any startup entry is cleaned up in the active hive
    RegDeleteValue(HKA, 'Software\Microsoft\Windows\CurrentVersion\Run', '{#MyAppName}');
  end
  else if CurUninstallStep = usPostUninstall then
  begin
    // ProjectDirs::from("io", "mouseroaming", "MouseRoaming") stores config & TLS certs here
    ConfigRoot := ExpandConstant('{userappdata}\mouseroaming\MouseRoaming');
    OrgRoot := ExpandConstant('{userappdata}\mouseroaming');
    if DirExists(ConfigRoot) and (not UninstallSilent) then
    begin
      PromptMsg := FmtMessage(CustomMessage('ConfirmRemoveUserData'), [ConfigRoot]);
      if MsgBox(PromptMsg, mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
      begin
        DelTree(ConfigRoot, True, True, True);
        RemoveDir(OrgRoot);
      end;
    end;
  end;
end;
