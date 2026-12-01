; *** Inno Setup 6 Traditional Chinese (繁體中文) messages for MouseRoaming ***

[LangOptions]
LanguageName=繁體中文
LanguageID=$0404
LanguageCodePage=950
DialogFontName=Microsoft JhengHei UI
DialogFontSize=9
WelcomeFontName=Microsoft JhengHei UI
WelcomeFontSize=14

[Messages]

; *** Application titles
SetupAppTitle=安裝程式
SetupWindowTitle=安裝 - %1
UninstallAppTitle=解除安裝
UninstallAppFullTitle=解除安裝 %1

; *** Misc. common
InformationTitle=資訊
ConfirmTitle=確認
ErrorTitle=錯誤

; *** SetupLdr messages
SetupLdrStartupMessage=這將會安裝 %1。您要繼續嗎？
LdrCannotCreateTemp=無法建立暫存檔。安裝已中止
LdrCannotExecTemp=無法在暫存資料夾中執行檔案。安裝已中止

; *** Startup error messages
LastErrorMessage=%1。%n%n錯誤 %2：%3
SetupFileMissing=安裝資料夾中缺少檔案 %1。請修正此問題或重新取得本程式的副本。
SetupFileCorrupt=安裝檔案已損毀。請重新取得本程式的副本。
SetupFileCorruptOrWrongVer=安裝檔案已損毀，或與此版本的安裝程式不相容。請重新取得本程式的副本。
InvalidParameter=命令列中傳遞了無效的參數：%n%n%1
SetupAlreadyRunning=安裝程式已經在執行中。
WindowsVersionNotSupported=此程式不支援您電腦上執行的 Windows 版本。
NotOnThisPlatform=此程式無法在 %1 上執行。
OnlyOnThisPlatform=此程式必須在 %1 上執行。
OnlyOnTheseArchitectures=此程式僅能安裝在支援下列處理器架構的 Windows 版本上：%n%n%1
WinVersionTooLowError=此程式需要 %1 版本 %2 或更新版本。
AdminPrivilegesRequired=安裝此程式時，您必須以系統管理員身分登入。
SetupAppRunningError=安裝程式偵測到 %1 目前正在執行中。%n%n請先關閉所有執行中的程式，再按「確定」繼續，或按「取消」離開。
UninstallAppRunningError=解除安裝程式偵測到 %1 目前正在執行中。%n%n請先關閉所有執行中的程式，再按「確定」繼續，或按「取消」離開。

; *** Startup questions
PrivilegesRequiredOverrideTitle=選擇安裝模式
PrivilegesRequiredOverrideInstruction=請選擇安裝模式
PrivilegesRequiredOverrideText1=%1 可為所有使用者安裝（需要系統管理員權限），或僅為您個人安裝。
PrivilegesRequiredOverrideText2=%1 可僅為您個人安裝，或為所有使用者安裝（需要系統管理員權限）。
PrivilegesRequiredOverrideAllUsers=為所有使用者安裝(&A)
PrivilegesRequiredOverrideAllUsersRecommended=為所有使用者安裝（建議，含自動設定防火牆）(&A)
PrivilegesRequiredOverrideCurrentUser=僅為我安裝(&M)
PrivilegesRequiredOverrideCurrentUserRecommended=僅為我安裝（建議）(&M)

; *** Misc. errors
ErrorCreatingDir=安裝程式無法建立資料夾「%1」
ErrorTooManyFilesInDir=無法在資料夾「%1」中建立檔案，因為該資料夾包含太多檔案

; *** Setup common messages
ExitSetupTitle=離開安裝程式
ExitSetupMessage=安裝尚未完成。如果您現在離開，此程式將不會被安裝。%n%n您可以隨時再次執行安裝程式以完成安裝。%n%n確定要離開安裝程式嗎？
AboutSetupMenuItem=關於安裝程式(&A)...
AboutSetupTitle=關於安裝程式
AboutSetupMessage=%1 版本 %2%n%3%n%n%1 首頁：%n%4

; *** Buttons
ButtonBack=< 上一步(&B)
ButtonNext=下一步(&N) >
ButtonInstall=安裝(&I)
ButtonOK=確定
ButtonCancel=取消
ButtonYes=是(&Y)
ButtonYesToAll=全部皆是(&A)
ButtonNo=否(&N)
ButtonNoToAll=全部皆否(&O)
ButtonFinish=完成(&F)
ButtonBrowse=瀏覽(&B)...
ButtonWizardBrowse=瀏覽(&R)...
ButtonNewFolder=建立新資料夾(&M)

; *** "Select Language" dialog messages
SelectLanguageTitle=選擇安裝語言
SelectLanguageLabel=請選擇安裝期間要使用的語言。

; *** Common wizard text
ClickNext=按「下一步」繼續，或按「取消」離開安裝程式。
BrowseDialogTitle=瀏覽資料夾
BrowseDialogLabel=請在下方清單中選擇一個資料夾，然後按「確定」。
NewFolderName=新資料夾

; *** "Welcome" wizard page
WelcomeLabel1=歡迎使用 [name] 安裝精靈
WelcomeLabel2=本精靈將在您的電腦上安裝 [name/ver]。%n%n建議您在繼續之前先關閉其他所有應用程式。

; *** "License Agreement" wizard page
WizardLicense=授權合約
LicenseLabel=在繼續之前，請先閱讀下列重要資訊。
LicenseLabel3=請詳閱下列授權合約。您必須接受此合約條款，才能繼續安裝。
LicenseAccepted=我同意此合約(&A)
LicenseNotAccepted=我不同意此合約(&D)

; *** "Select Destination Location" wizard page
WizardSelectDir=選擇目的地位置
SelectDirDesc=您希望將 [name] 安裝到哪裡？
SelectDirLabel3=安裝程式會將 [name] 安裝至下列資料夾。
SelectDirBrowseLabel=若要繼續，請按「下一步」。如果要選擇其他資料夾，請按「瀏覽」。
DiskSpaceGBLabel=至少需要 [gb] GB 的可用磁碟空間。
DiskSpaceMBLabel=至少需要 [mb] MB 的可用磁碟空間。
CannotInstallToNetworkDrive=安裝程式無法安裝到網路磁碟機。
CannotInstallToUNCPath=安裝程式無法安裝到 UNC 路徑。
InvalidPath=您必須輸入包含磁碟機代號的完整路徑，例如：%n%nC:\APP
InvalidDrive=您選擇的磁碟機或網路共用不存在或無法存取，請重新選擇。
DiskSpaceWarningTitle=磁碟空間不足
DiskSpaceWarning=安裝至少需要 %1 KB 的可用空間，但所選磁碟機僅剩 %2 KB 可用。%n%n確定仍要繼續嗎？
DirNameTooLong=資料夾名稱或路徑過長。
InvalidDirName=資料夾名稱無效。
BadDirName32=資料夾名稱不能包含下列任何字元：%n%n%1
DirExistsTitle=資料夾已存在
DirExists=資料夾：%n%n%1%n%n已經存在。您仍要安裝到此資料夾嗎？
DirDoesntExistTitle=資料夾不存在
DirDoesntExist=資料夾：%n%n%1%n%n不存在。要建立此資料夾嗎？

; *** "Select Additional Tasks" wizard page
WizardSelectTasks=選擇附加工作
SelectTasksDesc=要執行哪些附加工作？
SelectTasksLabel2=請選擇您在安裝 [name] 時希望安裝程式執行的附加工作，然後按「下一步」。

; *** "Select Start Menu Folder" wizard page
WizardSelectProgramGroup=選擇「開始」功能表資料夾
SelectStartMenuFolderDesc=安裝程式應該在何處建立程式捷徑？
SelectStartMenuFolderLabel3=安裝程式將在下列「開始」功能表資料夾中建立程式捷徑。
SelectStartMenuFolderBrowseLabel=若要繼續，請按「下一步」。如果要選擇其他資料夾，請按「瀏覽」。
MustEnterGroupName=您必須輸入資料夾名稱。
GroupNameTooLong=資料夾名稱或路徑過長。
InvalidGroupName=資料夾名稱無效。
BadGroupName=資料夾名稱不能包含下列任何字元：%n%n%1
NoProgramGroupCheck2=不要建立「開始」功能表資料夾(&D)

; *** "Ready to Install" wizard page
WizardReady=準備安裝
ReadyLabel1=安裝程式現在已準備好開始在您的電腦上安裝 [name]。
ReadyLabel2a=按「安裝」開始安裝，若要檢視或變更任何設定，請按「上一步」。
ReadyLabel2b=按「安裝」開始安裝。
ReadyMemoDir=目的地位置：
ReadyMemoGroup=「開始」功能表資料夾：
ReadyMemoTasks=附加工作：

; *** "Preparing to Install" wizard page
WizardPreparing=準備安裝
PreparingDesc=安裝程式正準備在您的電腦上安裝 [name]。
PreviousInstallNotCompleted=前一個程式的安裝或移除尚未完成，您需要重新啟動電腦以完成該項作業。%n%n重新啟動電腦後，請再次執行安裝程式以完成 [name] 的安裝。
CannotContinue=安裝程式無法繼續，請按「取消」離開。
ApplicationsFound=下列應用程式正在使用安裝程式需要更新的檔案。建議允許安裝程式自動關閉這些應用程式。
ApplicationsFound2=下列應用程式正在使用安裝程式需要更新的檔案。建議允許安裝程式自動關閉這些應用程式，安裝完成後將嘗試重新啟動它們。
CloseApplications=自動關閉應用程式(&A)
DontCloseApplications=不要關閉應用程式(&D)
ErrorCloseApplications=安裝程式無法自動關閉所有應用程式。建議您在繼續之前先手動關閉所有使用相關檔案的應用程式。
PrepareToInstallNeedsRestart=安裝程式必須重新啟動您的電腦。重新啟動後，請再次執行安裝程式以完成 [name] 的安裝。%n%n要立即重新啟動嗎？

; *** "Installing" wizard page
WizardInstalling=正在安裝
InstallingLabel=安裝程式正在您的電腦上安裝 [name]，請稍候。

; *** "Setup Completed" wizard page
FinishedHeadingLabel=完成 [name] 安裝精靈
FinishedLabelNoIcons=安裝程式已在您的電腦上完成 [name] 的安裝。
FinishedLabel=安裝程式已在您的電腦上完成 [name] 的安裝。您可以透過已建立的捷徑啟動此應用程式。
ClickFinish=按「完成」離開安裝程式。
FinishedRestartLabel=若要完成 [name] 的安裝，必須重新啟動您的電腦。要立即重新啟動嗎？
FinishedRestartMessage=若要完成 [name] 的安裝，必須重新啟動您的電腦。%n%n要立即重新啟動嗎？
YesRadio=是，立即重新啟動電腦(&Y)
NoRadio=否，稍後再自行重新啟動電腦(&N)
RunEntryExec=執行 %1
RunEntryShellExec=檢視 %1

; *** Installation status messages
StatusClosingApplications=正在關閉應用程式...
StatusCreateDirs=正在建立資料夾...
StatusExtractFiles=正在解壓縮檔案...
StatusCreateIcons=正在建立捷徑...
StatusCreateIniEntries=正在建立 INI 項目...
StatusCreateRegistryEntries=正在建立登錄檔項目...
StatusRegisterFiles=正在註冊檔案...
StatusSavingUninstall=正在儲存解除安裝資訊...
StatusRunProgram=正在完成安裝...
StatusRestartingApplications=正在重新啟動應用程式...
StatusRollback=正在還原變更...

; *** Installation errors
SetupAborted=安裝未完成。%n%n請修正問題後再重新執行安裝程式。
ErrorExecutingProgram=無法執行檔案：%n%1

; *** Uninstaller messages
ConfirmUninstall=您確定要完全移除 %1 及其所有元件嗎？
UninstallOnlyOnWin64=此安裝僅能在 64 位元 Windows 上解除安裝。
OnlyAdminCanUninstall=此安裝僅能由具備系統管理員權限的使用者解除安裝。
UninstallStatusLabel=正在從您的電腦移除 %1，請稍候。
UninstalledAll=%1 已成功從您的電腦移除。
UninstalledMost=%1 解除安裝完成。%n%n部分項目無法移除，您可手動刪除它們。
UninstalledAndNeedsRestart=若要完成 %1 的解除安裝，必須重新啟動您的電腦。%n%n要立即重新啟動嗎？
WizardUninstalling=解除安裝狀態
StatusUninstalling=正在解除安裝 %1...
ShutdownBlockReasonInstallingApp=正在安裝 %1。
ShutdownBlockReasonUninstallingApp=正在解除安裝 %1。

[CustomMessages]
NameAndVersion=%1 版本 %2
AdditionalIcons=附加捷徑：
CreateDesktopIcon=建立桌面捷徑(&D)
ProgramOnTheWeb=%1 官方網站
UninstallProgram=解除安裝 %1
LaunchProgram=啟動 %1
AutoStartProgramGroupDescription=開機自動啟動：
AutoStartProgram=自動啟動 %1
