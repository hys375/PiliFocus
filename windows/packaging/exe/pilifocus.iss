[Setup]
AppId=org.pilifocus.client
AppName=PiliFocus
AppVersion={#AppVersion}
AppPublisher=PiliFocus
VersionInfoVersion={#AppVersion}.0
DefaultDirName={localappdata}\Programs\PiliFocus
DefaultGroupName=PiliFocus
DisableProgramGroupPage=auto
AllowNoIcons=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutputDir}
OutputBaseFilename=PiliFocus-{#AppVersion}-Windows-x64-Setup
SetupIconFile=..\..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\PiliFocus.exe
Compression=lzma2/fast
SolidCompression=yes
WizardStyle=modern
CloseApplications=no
RestartApplications=no
DisableWelcomePage=no
DisableDirPage=no
ShowLanguageDialog=no
LanguageDetectionMethod=none
UsePreviousTasks=yes
UsePreviousAppDir=yes

[Languages]
Name: "zhcn"; MessagesFile: "ChineseSimplified.isl"

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式"; GroupDescription: "快捷方式"; Flags: unchecked
Name: "proxy"; Description: "使用本机代理启动 PiliFocus（127.0.0.1 端口 7897）"; GroupDescription: "仅在本机已配置此代理时勾选，不更改系统设置"; Flags: unchecked

[Files]
Source: "{#AppSource}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\PiliFocus"; Filename: "{app}\PiliFocus.exe"; WorkingDir: "{app}"; Tasks: not proxy
Name: "{group}\PiliFocus"; Filename: "{app}\Start-LocalProxy.cmd"; WorkingDir: "{app}"; IconFilename: "{app}\PiliFocus.exe"; Tasks: proxy; Flags: runminimized
Name: "{autodesktop}\PiliFocus"; Filename: "{app}\PiliFocus.exe"; WorkingDir: "{app}"; Tasks: desktopicon and not proxy
Name: "{autodesktop}\PiliFocus"; Filename: "{app}\Start-LocalProxy.cmd"; WorkingDir: "{app}"; IconFilename: "{app}\PiliFocus.exe"; Tasks: desktopicon and proxy; Flags: runminimized

[Run]
Filename: "{app}\PiliFocus.exe"; WorkingDir: "{app}"; Description: "启动 PiliFocus"; Tasks: not proxy; Flags: nowait postinstall skipifsilent
Filename: "{app}\Start-LocalProxy.cmd"; WorkingDir: "{app}"; Description: "通过本机代理启动 PiliFocus"; Tasks: proxy; Flags: nowait postinstall skipifsilent runminimized
