; Installateur Inno Setup : sans droits administrateur, un seul clic.
[Setup]
AppId={{5E0C6B1D-3B1C-4C0F-9A57-6D2F8E41B7A3}
AppName=WefitHub
AppVersion=1.0
AppPublisher=Wefit.club
DefaultDirName={localappdata}\Programs\WefitHub
PrivilegesRequired=lowest
DisableDirPage=yes
DisableProgramGroupPage=yes
OutputDir=dist
OutputBaseFilename=Installer-WefitHub
SetupIconFile=app\couleurs.ico
UninstallDisplayIcon={app}\WefitHub.exe
WizardStyle=modern
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"

[Messages]
FinishedLabel=WefitHub est installé.%n%nPour le garder dans la barre des tâches : clic droit sur son icône, puis « Épingler à la barre des tâches ».

[InstallDelete]
Type: files; Name: "{app}\Couleurs Wefit.exe"
Type: files; Name: "{userprograms}\Couleurs Wefit.lnk"
Type: files; Name: "{userdesktop}\Couleurs Wefit.lnk"

[Files]
Source: "dist\WefitHub.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\WefitHub"; Filename: "{app}\WefitHub.exe"
Name: "{userdesktop}\WefitHub"; Filename: "{app}\WefitHub.exe"

[Run]
Filename: "{app}\WefitHub.exe"; Description: "Ouvrir WefitHub"; Flags: nowait postinstall skipifsilent
