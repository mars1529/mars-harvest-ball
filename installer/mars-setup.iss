; 素材收割球 · 完整安装包脚本（Inno Setup 6）
; 安装目录由 GetDefaultDir 决定：优先 D:\Programs\素材收割球

#define AppName "素材收割球"
#define AppVer "1.0.0"
#define AppPub "素材收割球"

[Setup]
AppId={{7C1A9E64-2F3B-4D85-9A11-6E2F0B4D77C3}
AppName={#AppName}
AppVersion={#AppVer}
AppVerName={#AppName} {#AppVer}
AppPublisher={#AppPub}
VersionInfoDescription={#AppName} 安装程序
VersionInfoProductName={#AppName}
VersionInfoVersion={#AppVer}
DefaultDirName={code:GetDefaultDir}
DefaultGroupName={#AppName}
DisableDirPage=yes
DisableProgramGroupPage=yes
OutputDir=dist
OutputBaseFilename=素材收割球_完整安装包_v{#AppVer}
SetupIconFile=payload\mars.ico
UninstallDisplayIcon={app}\mars.ico
UninstallDisplayName={#AppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=no
AllowNoIcons=no

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"

[Messages]
WelcomeLabel1=欢迎安装 [name]
WelcomeLabel2=这会把便携版转成正式安装版，默认装到 D 盘，并在桌面和开始菜单创建快捷方式。%n%n点「下一步」继续。
WizardSelectTasks=选择附加任务
SelectTasksLabel2=按你的习惯勾选，然后点「下一步」。
WizardReady=准备安装
ReadyLabel1=现在开始安装 [name]。
ReadyLabel2a=点「安装」开始。
ButtonNext=下一步(&N) >
ButtonBack=< 上一步(&B)
ButtonInstall=安装(&I)
ButtonCancel=取消
ButtonFinish=完成(&F)
ButtonBrowse=浏览(&R)...
ButtonClose=关闭(&C)
FinishedHeadingLabel=[name] 装好了
FinishedLabelNoIcons=安装完成，从桌面图标启动即可。
FinishedLabel=安装完成，桌面和开始菜单都有「素材收割球」。
ClickFinish=点「完成」结束安装。
StatusCreateIcons=正在创建快捷方式...
StatusInstalling=正在安装...
StatusRollback=正在回滚...
ExitSetupTitle=退出安装
ExitSetupMessage=还没装完，确定要退出吗？
UninstalledAll=素材收割球已卸载。
ConfirmUninstall=确定要卸载 [name] 吗？素材库里的视频不会被删。
UninstallAppFullTitle=卸载 [name]
UninstallAppLabel=即将从下面这个位置卸载 [name]：
UninstallStatusLabel=正在删除文件...
UninstalledMost=卸载完成。有些数据文件保留在原地。

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式"; GroupDescription: "附加任务："; Flags: checkedonce
Name: "autostart"; Description: "开机自动启动悬浮球"; GroupDescription: "附加任务："; Flags: unchecked

[Files]
Source: "payload\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autodesktop}\素材收割球"; Filename: "{app}\runtime\python\pythonw.exe"; Parameters: """{app}\launcher.py"""; WorkingDir: "{app}"; IconFilename: "{app}\mars.ico"; Comment: "抓取微信视频号 / 抖音视频链接"; Tasks: desktopicon
Name: "{group}\素材收割球"; Filename: "{app}\runtime\python\pythonw.exe"; Parameters: """{app}\launcher.py"""; WorkingDir: "{app}"; IconFilename: "{app}\mars.ico"
Name: "{group}\卸载素材收割球"; Filename: "{uninstallexe}"
Name: "{userstartup}\素材收割球"; Filename: "{app}\runtime\python\pythonw.exe"; Parameters: """{app}\launcher.py"""; WorkingDir: "{app}"; IconFilename: "{app}\mars.ico"; Tasks: autostart

[Run]
Filename: "{app}\runtime\python\pythonw.exe"; Parameters: """{app}\launcher.py"""; WorkingDir: "{app}"; Description: "立即启动素材收割球"; Flags: nowait postinstall skipifsilent

[Code]
function GetDefaultDir(Param: String): String;
begin
  { 遵守用户规则：软件一律不装 C 盘 }
  if DirExists('D:\') then
    Result := 'D:\Programs\素材收割球'
  else
    Result := ExpandConstant('{sd}\Programs\素材收割球');
end;

procedure KillApp();
var
  Cmd: String;
  ResultCode: Integer;
begin
  Cmd := '-NoProfile -ExecutionPolicy Bypass -Command "' +
         'Get-CimInstance Win32_Process | Where-Object { ' +
         '$_.CommandLine -like ''*' + ExpandConstant('{app}') + '*''' +
         ' -and ($_.Name -like ''python*'' -or $_.Name -like ''powershell*'')' +
         ' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"';
  Exec('powershell.exe', Cmd, '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Sleep(500);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then KillApp();
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then KillApp();
end;
