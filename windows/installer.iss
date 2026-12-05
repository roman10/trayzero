#ifndef AppVersion
  #error Pass the version from pubspec.yaml with /DAppVersion
#endif

[Setup]
AppId=app.cleartray
AppName=Trayzero
AppVersion={#AppVersion}
AppPublisher=Trayzero
AppPublisherURL=https://trayzero.app
DefaultDirName={localappdata}\Programs\Trayzero
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
MinVersion=10.0.22000
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=runner\resources\app_icon.ico
UninstallDisplayIcon={app}\Trayzero.exe
OutputDir=..\build\desktop
OutputBaseFilename=Trayzero-Windows-x64-Setup
WizardStyle=modern
Compression=lzma2
SolidCompression=yes

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\Trayzero"; Filename: "{app}\Trayzero.exe"
