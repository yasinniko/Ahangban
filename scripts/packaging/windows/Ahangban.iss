[Setup]
AppId=Ahangban
AppName=Ahangban
AppVersion=1.0.0
DefaultDirName={localappdata}\Programs\Ahangban
DefaultGroupName=Ahangban
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\..\dist\windows
OutputBaseFilename=Ahangban-Setup
Compression=lzma2
SolidCompression=yes
UninstallDisplayIcon={app}\ahangban.exe

[Files]
Source: "..\..\..\dist\windows\Ahangban\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Ahangban"; Filename: "{app}\ahangban.exe"
