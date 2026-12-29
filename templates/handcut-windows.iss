; Canonical Handcut per-user Windows installer template (Inno Setup 6 or 7).
; Pass required defines via ISCC:
;   ISCC /DAppName=Shinku /DAppSlug=shinku /DAppId=<GUID> /DAppVersion=0.3.1 \
;        /DExeName=Shinku.exe /DSourceSpec=dist\* /DIconFile=assets\shinku.ico \
;        /DOutputDir=release /DOutputPrefix=Shinku handcut-windows.iss
;
; Optional defines:
;   /DAppVerName=Shinku               (defaults to AppName)
;   /DMinVersion=10.0                 (defaults to 10.0)
;   /DLegacyUninstallKey=Software\... (optional HKCU uninstall key removed on post-install)

#ifndef AppName
  #error AppName is required (e.g. /DAppName=Shinku)
#endif
#ifndef AppSlug
  #error AppSlug is required (e.g. /DAppSlug=shinku)
#endif
#ifndef AppId
  #error AppId GUID is required (e.g. /DAppId=6F0B0C1E-5B0B-4B43-9C0A-3D2A6C7E51F4)
#endif
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef AppVerName
  #define AppVerName AppName
#endif
#ifndef ExeName
  #define ExeName AppSlug + ".exe"
#endif
#ifndef SourceSpec
  #define SourceSpec ExeName
#endif
#ifndef OutputDir
  #define OutputDir "dist"
#endif
#ifndef OutputPrefix
  #define OutputPrefix AppSlug
#endif
#ifndef MinVersion
  #define MinVersion "10.0"
#endif
#define AppIdSetting "{{" + AppId + "}"

[Setup]
AppId={#AppIdSetting}
AppName={#AppName}
AppVerName={#AppVerName}
AppVersion={#AppVersion}
VersionInfoVersion={#AppVersion}
AppPublisher=Handcut
AppPublisherURL=https://github.com/handcut-sh/{#AppSlug}
AppSupportURL=https://github.com/handcut-sh/{#AppSlug}/issues
AppUpdatesURL=https://github.com/handcut-sh/{#AppSlug}/releases
DefaultDirName={userpf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
UsePreviousPrivileges=no
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion={#MinVersion}
Compression=lzma2
SolidCompression=yes
CloseApplications=yes
; Makes Windows draw the shortcuts again: it keeps showing an older version's icon otherwise.
ChangesAssociations=yes
UninstallDisplayIcon={app}\{#ExeName}
OutputDir={#OutputDir}
OutputBaseFilename={#OutputPrefix}-{#AppVersion}-windows-x64-setup
WizardStyle=modern
#ifdef IconFile
SetupIconFile={#IconFile}
#endif

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceSpec}"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\{#AppName}"; Filename: "{app}\{#ExeName}"; WorkingDir: "{app}"
Name: "{userdesktop}\{#AppName}"; Filename: "{app}\{#ExeName}"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#ExeName}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Clean up temporary files left behind by Handcut in-app updaters.
Type: files; Name: "{app}\{#ExeName}.old"
Type: files; Name: "{app}\{#ExeName}.new"
Type: files; Name: "{app}\{#ExeName}.update-old"
Type: filesandordirs; Name: "{app}\{#ExeName}.update"

[Code]
// Touches any pinned taskbar shortcut pointing at the installed executable so Windows 10/11
// re-reads its updated icon when ChangesAssociations notifies Explorer right after.
procedure RefreshTaskbarIcon();
var
  ScriptPath: String;
  Script: String;
  Code: Integer;
begin
  ScriptPath := ExpandConstant('{tmp}\handcut-refresh-icon.ps1');
  Script :=
    'param([string]$TargetExe)' + #13#10 +
    'try {' + #13#10 +
    '  $tb = Join-Path $env:APPDATA "Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar"' + #13#10 +
    '  $ws = New-Object -ComObject WScript.Shell' + #13#10 +
    '  Get-ChildItem -LiteralPath $tb -Filter "*.lnk" -ErrorAction SilentlyContinue | ForEach-Object {' + #13#10 +
    '    $s = $ws.CreateShortcut($_.FullName)' + #13#10 +
    '    if ($s.TargetPath -ieq $TargetExe) { $s.Save() }' + #13#10 +
    '  }' + #13#10 +
    '} catch {}' + #13#10;
  if SaveStringToFile(ScriptPath, Script, False) then
  begin
    Exec(
      ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
      '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + ScriptPath + '" "' +
      ExpandConstant('{app}\{#ExeName}') + '"',
      '', SW_HIDE, ewWaitUntilTerminated, Code
    );
    DeleteFile(ScriptPath);
  end;
  Exec(ExpandConstant('{sys}\ie4uinit.exe'), '-show', '', SW_HIDE, ewWaitUntilTerminated, Code);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
#ifdef LegacyUninstallKey
    RegDeleteKeyIncludingSubkeys(HKCU, '{#LegacyUninstallKey}');
#endif
    RefreshTaskbarIcon();
  end;
end;

procedure StopApp();
var
  Code: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/IM {#ExeName}', '', SW_HIDE, ewWaitUntilTerminated, Code);
  Sleep(2000);
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/IM {#ExeName} /F', '', SW_HIDE, ewWaitUntilTerminated, Code);
end;

// Locale-independent Windows 10/11 taskbar & Start unpin via IStartMenuPinnedList::RemoveFromList.
procedure UnpinFromTaskbar();
var
  ScriptPath: String;
  Script: String;
  Code: Integer;
begin
  ScriptPath := ExpandConstant('{tmp}\handcut-unpin.ps1');
  Script :=
    'param([string]$TargetExe, [string]$StartLnk)' + #13#10 +
    'try {' + #13#10 +
    '  Add-Type -TypeDefinition @"' + #13#10 +
    'using System;' + #13#10 +
    'using System.Runtime.InteropServices;' + #13#10 +
    'public static class HandcutUnpin {' + #13#10 +
    '  [ComImport, Guid("4CD19ADA-25A5-4A32-B3B7-347BEE5BE36B"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]' + #13#10 +
    '  interface IStartMenuPinnedList { [PreserveSig] int RemoveFromList(IShellItem pitem); }' + #13#10 +
    '  [ComImport, Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]' + #13#10 +
    '  interface IShellItem {}' + #13#10 +
    '  [DllImport("shell32.dll", CharSet = CharSet.Unicode)]' + #13#10 +
    '  static extern int SHCreateItemFromParsingName(string p, IntPtr b, ref Guid r, out IShellItem i);' + #13#10 +
    '  public static void Unpin(string path) {' + #13#10 +
    '    if (string.IsNullOrEmpty(path) || !System.IO.File.Exists(path)) return;' + #13#10 +
    '    Guid clsid = new Guid("A2A9545D-A0C2-42B4-9708-A0B2BADD77C8");' + #13#10 +
    '    Guid iid = new Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE");' + #13#10 +
    '    IShellItem item;' + #13#10 +
    '    if (SHCreateItemFromParsingName(path, IntPtr.Zero, ref iid, out item) != 0 || item == null) return;' + #13#10 +
    '    object obj = Activator.CreateInstance(Type.GetTypeFromCLSID(clsid));' + #13#10 +
    '    ((IStartMenuPinnedList)obj).RemoveFromList(item);' + #13#10 +
    '    Marshal.ReleaseComObject(obj); Marshal.ReleaseComObject(item);' + #13#10 +
    '  }' + #13#10 +
    '}' + #13#10 +
    '"@' + #13#10 +
    '  $tb = Join-Path $env:APPDATA "Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar"' + #13#10 +
    '  $ws = New-Object -ComObject WScript.Shell' + #13#10 +
    '  Get-ChildItem -LiteralPath $tb -Filter "*.lnk" -ErrorAction SilentlyContinue | ForEach-Object {' + #13#10 +
    '    if ($ws.CreateShortcut($_.FullName).TargetPath -ieq $TargetExe) { [HandcutUnpin]::Unpin($_.FullName) }' + #13#10 +
    '  }' + #13#10 +
    '  [HandcutUnpin]::Unpin($StartLnk)' + #13#10 +
    '  [HandcutUnpin]::Unpin($TargetExe)' + #13#10 +
    '} catch {}' + #13#10;
  if SaveStringToFile(ScriptPath, Script, False) then
  begin
    Exec(
      ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
      '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + ScriptPath + '" "' +
      ExpandConstant('{app}\{#ExeName}') + '" "' + ExpandConstant('{userprograms}\{#AppName}.lnk') + '"',
      '', SW_HIDE, ewWaitUntilTerminated, Code
    );
    DeleteFile(ScriptPath);
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    StopApp();
    UnpinFromTaskbar();
  end;
end;
