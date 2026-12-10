; Mortal Kombat II - PC native: installer
; Build: ISCC installer\mk2.iss   (output: installer\Output\MK2-PC-Native-Setup.exe)
; The player supplies their own ROM; setup has the game check it and copy it
; next to the exe. No game data is in the installer.
; Silent install: MK2-PC-Native-Setup.exe /VERYSILENT /ROM="C:\path\Mortal Kombat II (USA) (Rev 1).sfc"

#define AppName "Mortal Kombat II - PC native"
#define AppVersion "1.0"

[Setup]
AppId={{6B1F3C8E-4D2A-4C1B-9A55-A55B5C000006}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=kingzmanh
DefaultDirName={autopf}\Mortal Kombat II - PC native
DefaultGroupName=Mortal Kombat II - PC native
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputBaseFilename=MK2-PC-Native-Setup
SetupIconFile=..\res\mk2.ico
UninstallDisplayIcon={app}\mk2.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes

[Tasks]
Name: desktopicon; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"

[Files]
Source: "..\mk2.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\SDL2.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\Host Online.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\Join Online.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\third_party\LakeSnes\LICENSE.txt"; DestDir: "{app}"; DestName: "LakeSnes-LICENSE.txt"; Flags: ignoreversion

[Icons]
Name: "{group}\Mortal Kombat II"; Filename: "{app}\mk2.exe"
Name: "{group}\Mortal Kombat II - host an online game"; Filename: "{app}\mk2.exe"; Parameters: "--mp host"
Name: "{group}\Mortal Kombat II - join an online game"; Filename: "{app}\mk2.exe"; Parameters: "--mp join"
Name: "{group}\Read me"; Filename: "{app}\README.md"
Name: "{group}\Uninstall"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Mortal Kombat II"; Filename: "{app}\mk2.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\mk2.exe"; Description: "Play Mortal Kombat II now"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; the copied ROM and what the game writes, except the player's saves (mk2.srm)
Type: files; Name: "{app}\Mortal Kombat II (USA) (Rev 1).sfc"
Type: files; Name: "{app}\mk2.log"
Type: files; Name: "{app}\settings.ini"
Type: filesandordirs; Name: "{app}\coverage"

[Code]
var
  RomPage: TInputFileWizardPage;

function InitializeSetup: Boolean;
begin
  Result := True;
  { a silent install must be told where the ROM is, or it stops here }
  if WizardSilent and not FileExists(ExpandConstant('{param:ROM|}')) then begin
    Log('Silent install needs /ROM= pointing at the Mortal Kombat II (USA) version 1.1 ROM file.');
    Result := False;
  end;
end;

procedure InitializeWizard;
begin
  RomPage := CreateInputFilePage(wpSelectDir,
    'Your game ROM',
    'The game runs from your own copy of Mortal Kombat II.',
    'Pick your Mortal Kombat II (USA) version 1.1 ROM file. It is checked and copied into the game folder during setup.');
  RomPage.Add('Mortal Kombat II (USA) version 1.1 ROM (.sfc or .smc):', 'SNES ROM (*.sfc;*.smc)|*.sfc;*.smc|All files|*.*', '.sfc');
  RomPage.Values[0] := ExpandConstant('{param:ROM|}');
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = RomPage.ID then begin
    Log('ROM file: [' + RomPage.Values[0] + ']');
    if not FileExists(RomPage.Values[0]) then begin
      MsgBox('Please pick your Mortal Kombat II (USA) version 1.1 ROM file.', mbError, MB_OK);
      Result := False;
    end;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Code: Integer;
  App: String;
begin
  if CurStep = ssPostInstall then begin
    App := ExpandConstant('{app}');
    WizardForm.StatusLabel.Caption := 'Checking and copying your ROM...';
    if not Exec(App + '\mk2.exe', '--import "' + RomPage.Values[0] + '"', App, SW_HIDE, ewWaitUntilTerminated, Code) or (Code <> 0) then
      MsgBox('That file is not Mortal Kombat II (USA) version 1.1.' + #13#10 +
             'The game will ask for the ROM again when it starts.', mbError, MB_OK);
  end;
end;
