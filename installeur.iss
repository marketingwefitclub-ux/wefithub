; Installateur Inno Setup : sans droits administrateur, un seul clic.
[Setup]
AppId={{5E0C6B1D-3B1C-4C0F-9A57-6D2F8E41B7A3}
AppName=Couleurs Wefit
AppVersion=1.0
AppPublisher=Wefit.club
DefaultDirName={localappdata}\Programs\Couleurs Wefit
PrivilegesRequired=lowest
DisableDirPage=yes
DisableProgramGroupPage=yes
OutputDir=dist
OutputBaseFilename=Installer-Couleurs-Wefit
SetupIconFile=app\couleurs.ico
UninstallDisplayIcon={app}\Couleurs Wefit.exe
WizardStyle=modern
Compression=lzma2
SolidCompression=yes

[Languages]
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"

[Messages]
FinishedLabel=Couleurs Wefit est installé.%n%nPour le garder dans la barre des tâches : clic droit sur son icône, puis « Épingler à la barre des tâches ».

[Files]
Source: "dist\Couleurs Wefit.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\Couleurs Wefit"; Filename: "{app}\Couleurs Wefit.exe"
Name: "{userdesktop}\Couleurs Wefit"; Filename: "{app}\Couleurs Wefit.exe"

[Run]
Filename: "{app}\Couleurs Wefit.exe"; Description: "Ouvrir Couleurs Wefit"; Flags: nowait postinstall skipifsilent
