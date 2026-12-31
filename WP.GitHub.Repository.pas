/// Shared by the package and GitHubTrendingFetcher.exe: the record and the files they exchange.
unit WP.GitHub.Repository;

interface

type
  TRepository = record
    RepoName: string;
    RepoURL: string;
    Author: string;
    AvatarUrl: string;
    Description: string;
    Language: string;
    StarCount: Integer;
    ForkCount: Integer;
    IssuCount: Integer;
    CreatedDate: TDateTime;
    function ToLine: string;
    function FromLine(const ALine: string): Boolean;
    function IsValid: Boolean;
  end;

function CacheDir: string;
function ListFileName(const APeriod, ALanguage: string): string;
function AvatarFileName(const AAvatarUrl: string): string;
/// The URL encoded language part of the GitHub search, empty for all languages
function LanguageFilter(const ALanguage: string): string;
function LoadRepositories(const AFileName: string): TArray<TRepository>;
/// The number of rows to show, ATopOnly limits them to the top 10
function VisibleCount(const ARepositories: TArray<TRepository>; ATopOnly: Boolean): Integer;
/// Most stars first. Ascending reverses only the first ACount, so the top 10 stay the ones with the most stars.
procedure SortByStars(var ARepositories: TArray<TRepository>; ACount: Integer; AAscending: Boolean);
/// Readers never see a half-written file.
procedure ReplaceFile(const ATempName, AFileName: string);

implementation

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.DateUtils, System.Math, System.Generics.Collections,
  System.Generics.Defaults, WP.GitHub.Constants;

const
  cFieldCount = 10;
  cTopCount = 10;

function CacheDir: string;
begin
  Result := IncludeTrailingPathDelimiter(GetEnvironmentVariable('LOCALAPPDATA')) + 'GithubTrendings\';
end;

function ListFileName(const APeriod, ALanguage: string): string;
begin
  Result := CacheDir + ALanguage.ToLower.Replace('/', '_') + '_' + APeriod.ToLower + '.tsv';
end;

function AvatarFileName(const AAvatarUrl: string): string;
begin
  // https://avatars.githubusercontent.com/u/123?v=4 -> u_123_v_4.png
  Result := '';
  if not AAvatarUrl.StartsWith(cAvatarHost) then
    Exit;
  for var LvChar in AAvatarUrl.Substring(Length(cAvatarHost)) do
    if CharInSet(LvChar, ['0'..'9', 'a'..'z', 'A'..'Z']) then
      Result := Result + LvChar
    else
      Result := Result + '_';
  Result := CacheDir + Result + '.png';
end;

function LanguageFilter(const ALanguage: string): string;
begin
  if SameText(ALanguage, cAny) then
    Result := ''
  else if SameText(ALanguage, cC) then
    Result := 'language:c+language:c%2B%2B+' // GitHub silently ignores the whole filter for "language:c/c++"
  else
    Result := 'language:' + ALanguage.ToLower.Replace('#', '%23') + '+';
end;

function LoadRepositories(const AFileName: string): TArray<TRepository>;
var
  LvLines: TStringList;
  LvRepository: TRepository;
begin
  Result := [];
  LvLines := TStringList.Create;
  try
    LvLines.LoadFromFile(AFileName, TEncoding.UTF8);
    for var LvLine in LvLines do
      if LvRepository.FromLine(LvLine) then
        Result := Result + [LvRepository];
  finally
    LvLines.Free;
  end;
end;

function VisibleCount(const ARepositories: TArray<TRepository>; ATopOnly: Boolean): Integer;
begin
  Result := Length(ARepositories);
  if ATopOnly then
    Result := Min(Result, cTopCount);
end;

procedure SortByStars(var ARepositories: TArray<TRepository>; ACount: Integer; AAscending: Boolean);
begin
  TArray.Sort<TRepository>(ARepositories, TComparer<TRepository>.Construct(
    function(const ALeft, ARight: TRepository): Integer
    begin
      Result := ARight.StarCount - ALeft.StarCount;
      if Result = 0 then
        Result := CompareText(ALeft.RepoURL, ARight.RepoURL);
    end));
  if not AAscending then
    Exit;

  for var I := 0 to ACount div 2 - 1 do
  begin
    var LvRepository := ARepositories[I];
    ARepositories[I] := ARepositories[ACount - 1 - I];
    ARepositories[ACount - 1 - I] := LvRepository;
  end;
end;

procedure ReplaceFile(const ATempName, AFileName: string);
begin
  for var I := 1 to 10 do
  begin
    if MoveFileEx(PChar(ATempName), PChar(AFileName), MOVEFILE_REPLACE_EXISTING) then
      Exit;
    Sleep(50); // the IDE may be reading the old file right now
  end;
  RaiseLastOSError;
end;

{ TRepository }

function TRepository.IsValid: Boolean;
begin
  // These values end up in ShellExecute and in the git command line.
  Result := RepoURL.StartsWith(cGitHubURL + '/') and (RepoName <> '');
  for var LvChar in RepoURL.Substring(Length(cGitHubURL)) + RepoName do
    if not CharInSet(LvChar, ['0'..'9', 'a'..'z', 'A'..'Z', '-', '_', '.', '/']) then
      Exit(False);
end;

function TRepository.ToLine: string;

  function Clean(const AValue: string): string;
  begin
    Result := AValue;
    for var I := 1 to Length(Result) do
      if Result[I] < ' ' then
        Result[I] := ' ';
    Result := Result.Trim;
  end;

begin
  Result := string.Join(#9, [Clean(RepoName), Clean(RepoURL), Clean(Author), Clean(AvatarUrl),
    Clean(Description), Clean(Language), StarCount.ToString, ForkCount.ToString, IssuCount.ToString,
    DateToISO8601(CreatedDate, False)]);
end;

function TRepository.FromLine(const ALine: string): Boolean;
var
  LvFields: TArray<string>;
begin
  Self := Default(TRepository);
  LvFields := ALine.Split([#9]);
  if Length(LvFields) <> cFieldCount then
    Exit(False);

  RepoName := LvFields[0];
  RepoURL := LvFields[1];
  Author := LvFields[2];
  AvatarUrl := LvFields[3];
  Description := LvFields[4];
  Language := LvFields[5];
  StarCount := StrToIntDef(LvFields[6], 0);
  ForkCount := StrToIntDef(LvFields[7], 0);
  IssuCount := StrToIntDef(LvFields[8], 0);
  Result := TryISO8601ToDate(LvFields[9], CreatedDate, False) and IsValid;
end;

end.
