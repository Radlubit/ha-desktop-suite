#ifndef AppVersion
  #define AppVersion "4.2.10"
#endif

[Setup]
AppId={{B4E7F1C2-9D3A-4F6B-8C21-7A9E4D2F1088}
AppName=HA Desktop
AppVersion={#AppVersion}
AppPublisher=Radlubit
AppPublisherURL=https://github.com/Radlubit/ha-desktop-suite
AppSupportURL=https://github.com/Radlubit/ha-desktop-suite/issues
DefaultDirName={autopf}\HA Desktop
DefaultGroupName=HA Desktop
OutputDir={#RepoRoot}\release
OutputBaseFilename=HA-Desktop-Setup-{#AppVersion}
Compression=lzma2
SolidCompression=yes
PrivilegesRequired=lowest
CloseApplications=yes
RestartApplications=no

[Files]
Source: "{#RepoRoot}\dist\win\HA-Desktop\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs

[Icons]
Name: "{group}\HA Desktop"; Filename: "{app}\HA-Desktop.exe"; Parameters: "--toggle"; AppUserModelID: "Radlubit.HADesktop"
Name: "{autodesktop}\HA Desktop"; Filename: "{app}\HA-Desktop.exe"; Parameters: "--toggle"; AppUserModelID: "Radlubit.HADesktop"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Создать ярлык на рабочем столе"; Flags: unchecked
Name: "autostart"; Description: "Запускать вместе с Windows"; Flags: checkedonce

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "HADesktop"; ValueData: """{app}\HA-Desktop.exe"""; Tasks: autostart

[Run]
Filename: "{app}\HA-Desktop.exe"; Parameters: "--show"; Description: "Запустить HA Desktop"; Flags: nowait postinstall skipifsilent
