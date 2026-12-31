/// Does the network, JSON and image decoding work outside of the IDE process.
///   GitHubTrendingFetcher list <period> <language>
///   GitHubTrendingFetcher avatars <url> [<url> ...]
/// Exit code 0 = done, 1 = failed and the reason is in <list file>.err
program GitHubTrendingFetcher;

uses
  Winapi.Windows,
  Winapi.GDIPAPI,
  Winapi.GDIPOBJ,
  Winapi.GDIPUTIL,
  Winapi.ActiveX,
  System.SysUtils,
  System.Classes,
  System.DateUtils,
  System.IOUtils,
  System.JSON,
  System.Threading,
  System.Net.HttpClient,
  WP.GitHub.Constants in 'WP.GitHub.Constants.pas',
  WP.GitHub.Repository in 'WP.GitHub.Repository.pas';

const
  cAvatarSize = 128;
  cAvatarDays = 30;

function HttpGet(const AURL: string): IHTTPResponse;
var
  LvClient: THTTPClient;
begin
  LvClient := THTTPClient.Create;
  try
    LvClient.ConnectionTimeout := 5000;
    LvClient.SendTimeout := 5000;
    LvClient.ResponseTimeout := 15000;
    Result := LvClient.Get(AURL);
  finally
    LvClient.Free;
  end;
end;

function TempName(const AFileName: string): string;
begin
  Result := AFileName + '.' + GetCurrentProcessId.ToString + '.tmp';
end;

function SearchURL(const APeriod, ALanguage: string): string;
const
  cFormat = 'yyyy-mm-dd"T"hh":"nn":"ss"Z"';
var
  LvTo, LvFrom: TDateTime;
begin
  LvTo := TTimeZone.Local.ToUniversalTime(Now);
  if SameText(APeriod, cWeekly) then
    LvFrom := IncDay(LvTo, -7)
  else if SameText(APeriod, cMonthly) then
    LvFrom := IncDay(LvTo, -30)
  else if SameText(APeriod, cYearly) then
    LvFrom := IncDay(LvTo, -365)
  else
    LvFrom := IncDay(LvTo, -1);

  Result := cURL.Replace('%language', LanguageFilter(ALanguage))
    .Replace('%created', FormatDateTime(cFormat, LvFrom) + '..' + FormatDateTime(cFormat, LvTo));
end;

function FetchList(const APeriod, ALanguage: string): TArray<string>;
var
  LvResponse: IHTTPResponse;
  LvJSON: TJSONValue;
  LvItems: TJSONArray;
  LvRepository: TRepository;
  LvLines: TStringList;
  LvFileName: string;
begin
  Result := [];
  LvResponse := HttpGet(SearchURL(APeriod, ALanguage));
  case LvResponse.StatusCode of
    200: ;
    403, 429: raise Exception.Create('GitHub rate limit reached, please try again in a minute.');
  else
    raise Exception.CreateFmt('GitHub answered %d %s', [LvResponse.StatusCode, LvResponse.StatusText]);
  end;

  LvLines := TStringList.Create;
  LvJSON := TJSONObject.ParseJSONValue(LvResponse.ContentAsString(TEncoding.UTF8));
  try
    if not Assigned(LvJSON) or not LvJSON.TryGetValue<TJSONArray>('items', LvItems) then
      raise Exception.Create('GitHub sent an unexpected answer.');

    for var LvItem in LvItems do
    begin
      LvRepository := Default(TRepository);
      LvRepository.RepoName := LvItem.GetValue<string>('name');
      LvRepository.RepoURL := LvItem.GetValue<string>('html_url');
      LvRepository.Description := LvItem.GetValue<string>('description', '');
      LvRepository.CreatedDate := ISO8601ToDate(LvItem.GetValue<string>('created_at'), False);
      LvRepository.Language := LvItem.GetValue<string>('language', '');
      LvRepository.StarCount := LvItem.GetValue<Integer>('stargazers_count', 0);
      LvRepository.ForkCount := LvItem.GetValue<Integer>('forks', 0);
      LvRepository.IssuCount := LvItem.GetValue<Integer>('open_issues', 0);
      LvRepository.Author := LvItem.GetValue<string>('owner.login', '');
      LvRepository.AvatarUrl := LvItem.GetValue<string>('owner.avatar_url', '');
      LvLines.Add(LvRepository.ToLine);
      Result := Result + [LvRepository.AvatarUrl];
    end;

    LvFileName := ListFileName(APeriod, ALanguage);
    LvLines.SaveToFile(TempName(LvFileName), TEncoding.UTF8);
    ReplaceFile(TempName(LvFileName), LvFileName);
  finally
    LvJSON.Free;
    LvLines.Free;
  end;
end;

procedure SaveRoundPng(const ASource: TStream; const AFileName: string);
var
  LvSource, LvSquare, LvRound: TGPBitmap;
  LvGraphics: TGPGraphics;
  LvBrush: TGPTextureBrush;
  LvStream: IStream;
  LvPng: TGUID;
begin
  LvStream := TStreamAdapter.Create(ASource);
  LvSource := TGPBitmap.Create(LvStream);
  LvSquare := TGPBitmap.Create(cAvatarSize, cAvatarSize, PixelFormat32bppARGB);
  LvRound := TGPBitmap.Create(cAvatarSize, cAvatarSize, PixelFormat32bppARGB);
  try
    if LvSource.GetWidth = 0 then
      Exit;

    LvGraphics := TGPGraphics.Create(LvSquare);
    try
      LvGraphics.SetInterpolationMode(InterpolationModeHighQualityBicubic);
      LvGraphics.DrawImage(LvSource, 0, 0, cAvatarSize, cAvatarSize);
    finally
      LvGraphics.Free;
    end;

    LvBrush := TGPTextureBrush.Create(LvSquare);
    LvGraphics := TGPGraphics.Create(LvRound);
    try
      LvGraphics.SetSmoothingMode(SmoothingModeAntiAlias);
      LvGraphics.FillEllipse(LvBrush, 0, 0, cAvatarSize - 1, cAvatarSize - 1);
    finally
      LvGraphics.Free;
      LvBrush.Free;
    end;

    GetEncoderClsid('image/png', LvPng);
    if LvRound.Save(TempName(AFileName), LvPng) = Ok then
      ReplaceFile(TempName(AFileName), AFileName);
  finally
    LvRound.Free;
    LvSquare.Free;
    LvSource.Free;
  end;
end;

procedure FetchAvatars(const AURLs: TArray<string>);
var
  LvUnique: TStringList;
begin
  LvUnique := TStringList.Create(dupIgnore, True, False);
  try
    for var LvURL in AURLs do
      if (AvatarFileName(LvURL) <> '') and not FileExists(AvatarFileName(LvURL)) then
        LvUnique.Add(LvURL);

    TParallel.For(0, LvUnique.Count - 1,
      procedure(AIndex: Integer)
      var
        LvURL, LvSeparator: string;
        LvResponse: IHTTPResponse;
      begin
        try
          LvURL := LvUnique[AIndex];
          LvSeparator := '?';
          if LvURL.Contains('?') then
            LvSeparator := '&';
          LvResponse := HttpGet(LvURL + LvSeparator + 's=' + IntToStr(cAvatarSize));
          if LvResponse.StatusCode = 200 then
            SaveRoundPng(LvResponse.ContentStream, AvatarFileName(LvURL));
        except
          // A missing picture is not an error, the list shows the author's initial instead.
        end;
      end);
  finally
    LvUnique.Free;
  end;
end;

procedure DeleteOldAvatars;
begin
  for var LvFile in TDirectory.GetFiles(CacheDir, '*.png') + TDirectory.GetFiles(CacheDir, '*.tmp') do
    try
      if DaysBetween(Now, TFile.GetLastWriteTime(LvFile)) > cAvatarDays then
        DeleteFile(PChar(LvFile));
    except
      // The fetcher of another IDE was faster.
    end;
end;

procedure Run;
var
  LvURLs: TArray<string>;
begin
  ForceDirectories(CacheDir);
  if SameText(ParamStr(1), 'list') and (ParamCount = 3) then
  begin
    DeleteFile(PChar(ListFileName(ParamStr(2), ParamStr(3)) + '.err')); // of an earlier run
    try
      LvURLs := FetchList(ParamStr(2), ParamStr(3));
    except
      on E: Exception do
      begin
        ExitCode := 1;
        TFile.WriteAllText(ListFileName(ParamStr(2), ParamStr(3)) + '.err', E.Message, TEncoding.UTF8);
        Exit;
      end;
    end;
    DeleteOldAvatars;
  end
  else if SameText(ParamStr(1), 'avatars') then
    for var I := 2 to ParamCount do
      LvURLs := LvURLs + [ParamStr(I)]
  else
  begin
    ExitCode := 1;
    Exit;
  end;
  FetchAvatars(LvURLs);
end;

begin
  // Never show a dialog: nobody is looking at this process.
  NoErrMsg := True;
  SetErrorMode(SEM_FAILCRITICALERRORS or SEM_NOGPFAULTERRORBOX);
  try
    Run;
  except
    ExitCode := 1;
  end;
end.
