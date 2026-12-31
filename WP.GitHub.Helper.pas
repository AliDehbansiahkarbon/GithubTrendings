{ ***************************************************}
{   Auhtor: Ali Dehbansiahkarbon(adehban@gmail.com)  }
{   GitHub: https://github.com/AliDehbansiahkarbon   }
{ ***************************************************}

unit WP.GitHub.Helper;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.IOUtils, System.UITypes, Vcl.Dialogs,
  Vcl.Controls, ToolsAPI, WP.GitHub.Constants, WP.GitHub.Setting, WP.GitHub.CustomMessage;

type
  TGitHubHelper = class
  private
    class function StartProcess(ACommandLine: string; AFlags: DWORD): THandle; static;
    class function FindFirstDelphiProject(const Directory: string): string; static;
    class function GetGitExecutable: string; static;
  public
    /// Both return a process handle that the caller has to close. Nothing in here waits for a process.
    class function StartFetcher(const AArguments: string): THandle; static;
    /// Returns 0 if the user cancelled the folder selection
    class function StartGitClone(const ARepoURL, ARepoName: string; out AFolder: string): THandle; static;
    class procedure OpenProjectInIDE(const ProjectDirectoryPath: string); static;
  end;

implementation

{ TGitHubHelper }

class function TGitHubHelper.StartProcess(ACommandLine: string; AFlags: DWORD): THandle;
var
  LvStartupInfo: TStartupInfo;
  LvProcessInfo: TProcessInformation;
begin
  LvStartupInfo := Default(TStartupInfo);
  LvStartupInfo.cb := SizeOf(LvStartupInfo);
  UniqueString(ACommandLine); // CreateProcess writes into it
  // Not in the current folder: cmd.exe would prefer a git.bat of an opened project to the git in the PATH
  Win32Check(CreateProcess(nil, PChar(ACommandLine), nil, nil, False, AFlags, nil,
    PChar(GetEnvironmentVariable('SystemRoot')), LvStartupInfo, LvProcessInfo));
  CloseHandle(LvProcessInfo.hThread);
  Result := LvProcessInfo.hProcess;
end;

class function TGitHubHelper.StartFetcher(const AArguments: string): THandle;
var
  LvFileName: string;
begin
  LvFileName := ExtractFilePath(GetModuleName(HInstance)) + cFetcherExe;
  if not FileExists(LvFileName) then
    raise Exception.Create(LvFileName + ' is missing. Please build all projects of GitHubTrendingGroup.groupproj.');
  Result := StartProcess(Format('"%s" %s', [LvFileName, AArguments]), 0);
end;

class function TGitHubHelper.GetGitExecutable: string;
begin
  Result := TSingletonSettings.Instance.GitPath.Trim;
  if Result.IsEmpty or not FileExists(Result) then
    Result := 'git';
end;

class function TGitHubHelper.StartGitClone(const ARepoURL, ARepoName: string; out AFolder: string): THandle;
var
  LvOpenDialog: TFileOpenDialog;
begin
  Result := 0;
  LvOpenDialog := TFileOpenDialog.Create(nil);
  try
    LvOpenDialog.Options := LvOpenDialog.Options + [fdoPickFolders]; // Enable folder selection
    LvOpenDialog.Title := 'Select Target Folder for Cloning Repository';
    if not LvOpenDialog.Execute then
      Exit;
    AFolder := IncludeTrailingPathDelimiter(LvOpenDialog.FileName) + ARepoName;
  finally
    LvOpenDialog.Free;
  end;

  // /S removes only the outer quotes. The window stays open when git fails, so its message can be read.
  Result := StartProcess(Format('cmd.exe /S /C ""%s" clone "%s" "%s" || (pause & exit 1)"',
    [GetGitExecutable, ARepoURL, AFolder]), CREATE_NEW_CONSOLE);
end;

function ShowStyledMessage(const MsgText, MsgCaption: string): Integer;
var
  MsgForm: TFrm_CustomMSG;
begin
  MsgForm := TFrm_CustomMSG.CreateMessage(MsgText, MsgCaption);
  try
    TSingletonSettings.RegisterFormClassForTheming(TFrm_CustomMSG, MsgForm);
    Result := MsgForm.ShowModal;
  finally
    MsgForm.Free;
  end;
end;

class procedure TGitHubHelper.OpenProjectInIDE(const ProjectDirectoryPath: string);
var
  ModuleServices: IOTAModuleServices;
begin
  var LvFullPath := FindFirstDelphiProject(ProjectDirectoryPath);
  if LvFullPath.Trim.IsEmpty then
    Exit
  else
  begin
    var LvMsg := 'A project file with the name "' + ExtractFileName(LvFullPath) + '" has been found,'
               + sLineBreak + 'Would you like to open it in the IDE now?';

    if ShowStyledMessage(LvMsg, 'Open Project') = mrYes then
    begin
      ModuleServices := BorlandIDEServices as IOTAModuleServices;
      if Assigned(ModuleServices) then
      begin
        try
          ModuleServices.OpenModule(LvFullPath);
        except on E: Exception do
          ShowMessage('Error opening project: ' + E.Message);
        end;
      end
      else
        ShowMessage('Module services are not available in the IDE.');
    end;
  end;
end;

class function TGitHubHelper.FindFirstDelphiProject(const Directory: string): string;
var
  Files: TArray<string>;
begin
  // The main folder first, the subfolders often contain only samples
  for var LvOption in [TSearchOption.soTopDirectoryOnly, TSearchOption.soAllDirectories] do
    for var LvMask in ['*.groupproj', '*.dproj', '*.dpr'] do
    begin
      Files := TDirectory.GetFiles(Directory, LvMask, LvOption);
      if Length(Files) > 0 then
        Exit(Files[0]);
    end;
  Result := '';
end;

end.
