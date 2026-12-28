; Instalador de AFRWIDGETS (Inno Setup 6). Se instala para el usuario actual, sin permisos de administrador.
; Lo genera scripts/build.ps1; a mano: ISCC.exe installer\afrwidgets.iss

#define AppName "AFRWIDGETS"
#define AppVersion "1.0.0"
#define AppExe "afrwidgets.exe"

[Setup]
AppId={{6B0E2F7C-4A31-4C55-9E3B-AF7D1D0C2026}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=Pedro Gómez
AppPublisherURL=https://pedrogomez.dev/proyecto/afrwidgets
AppSupportURL=https://pedrogomez.dev/proyecto/afrwidgets
DefaultDirName={localappdata}\Programs\{#AppName}
DisableProgramGroupPage=yes
DisableDirPage=yes
DisableReadyPage=yes
PrivilegesRequired=lowest
OutputDir=..\dist
OutputBaseFilename=AFRWIDGETS-Setup-{#AppVersion}
SetupIconFile=..\dist\previews\afrwidgets.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
WizardSizePercent=100
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
AppMutex=Local\AFRWIDGETS
CloseApplications=yes
LicenseFile=..\LICENSE

[Languages]
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "autostart"; Description: "Abrir AFRWIDGETS al iniciar Windows"; GroupDescription: "Opciones:"
Name: "desktopicon"; Description: "Crear un acceso directo en el escritorio"; GroupDescription: "Opciones:"; Flags: unchecked

[Files]
Source: "..\dist\app\{#AppExe}"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{userdesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "Abrir AFRWIDGETS ahora"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{sys}\taskkill.exe"; Parameters: "/IM {#AppExe} /F"; Flags: runhidden; RunOnceId: "CerrarAFRWIDGETS"

[UninstallDelete]
Type: filesandordirs; Name: "{userappdata}\{#AppName}"

[Code]
procedure RegisterAutostartTask(const ExePath: string);
var
  Service, Root, Def, Principal, Triggers, Trigger, Settings, Actions, Action: Variant;
  UserId, Domain, User: string;
begin
  try
    Service := CreateOleObject('Schedule.Service');
    Service.Connect();
    Root := Service.GetFolder('\');
    Def := Service.NewTask(0);
    Principal := Def.Principal;
    Principal.LogonType := 3;
    Principal.RunLevel := 0;
    User := Service.ConnectedUser;
    Domain := Service.ConnectedDomain;
    if Domain <> '' then
      UserId := Domain + '\' + User
    else
      UserId := User;
    Triggers := Def.Triggers;
    Trigger := Triggers.Create(9);
    if UserId <> '' then
      Trigger.UserId := UserId;
    Settings := Def.Settings;
    Settings.DisallowStartIfOnBatteries := False;
    Settings.StopIfGoingOnBatteries := False;
    Settings.ExecutionTimeLimit := 'PT0S';
    Settings.Priority := 4;
    Settings.MultipleInstances := 2;
    Actions := Def.Actions;
    Action := Actions.Create(0);
    Action.Path := ExePath;
    Action.WorkingDirectory := ExtractFileDir(ExePath);
    Root.RegisterTaskDefinition('AFRWIDGETS', Def, 6, '', '', 3);
    RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'AFRWIDGETS');
  except
    RegWriteStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'AFRWIDGETS', '"' + ExePath + '"');
  end;
end;

procedure RemoveAutostartTask;
var
  Service, Root: Variant;
begin
  try
    Service := CreateOleObject('Schedule.Service');
    Service.Connect();
    Root := Service.GetFolder('\');
    Root.DeleteTask('AFRWIDGETS', 0);
  except
  end;
  RegDeleteValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'AFRWIDGETS');
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
    if WizardIsTaskSelected('autostart') then
      RegisterAutostartTask(ExpandConstant('{app}\{#AppExe}'))
    else
      RemoveAutostartTask;
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    RemoveAutostartTask;
end;
