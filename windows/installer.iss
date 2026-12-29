#ifndef AppVersion
  #error Pass the version from pubspec.yaml with /DAppVersion
#endif

#if FileExists(AddBackslash(SourcePath) + "..\build\windows\x64\runner\Release\trayzero-mcp-qa.exe")
  #error The Release folder holds a Dev or QA build. Run flutter clean and build again.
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

[Registry]
; The AI assistants switch (runner\assistant_host.cpp).
Root: HKCU; Subkey: "Software\Trayzero\Assistants"; Flags: dontcreatekey uninsdeletekey
Root: HKCU; Subkey: "Software\Trayzero"; Flags: dontcreatekey uninsdeletekeyifempty

[Code]
procedure TaskKill(const Parameters: String; var ResultCode: Integer);
begin
  if not Exec(ExpandConstant('{sys}\taskkill.exe'), Parameters, '', SW_HIDE,
    ewWaitUntilTerminated, ResultCode) then
    ResultCode := -1;
end;

// An AI app may have trayzero-mcp.exe open, which would keep the file from
// being replaced. It has no window to close and holds no data.
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  TaskKill('/F /IM trayzero-mcp.exe', ResultCode);
  Result := '';
end;

// Trayzero can be running without a window, for an AI app. The helpers go
// first, since they would start it again.
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  ResultCode: Integer;
begin
  if CurUninstallStep <> usUninstall then
    Exit;
  TaskKill('/F /IM trayzero-mcp.exe', ResultCode);
  // Asks it to close, then makes it.
  TaskKill('/IM Trayzero.exe', ResultCode);
  if ResultCode = 0 then
    Sleep(3000);
  TaskKill('/F /IM Trayzero.exe', ResultCode);
end;
