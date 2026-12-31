/// Run it from the command line, it prints OK or stops at the first failed assertion.
program RepositoryTest;

{$APPTYPE CONSOLE}
{$ASSERTIONS ON}

uses
  System.SysUtils,
  WP.GitHub.Constants in '..\WP.GitHub.Constants.pas',
  WP.GitHub.Repository in '..\WP.GitHub.Repository.pas';

var
  LvIn, LvOut: TRepository;
  LvList: TArray<TRepository>;
begin
  try
    LvIn := Default(TRepository);
    LvIn.RepoName := 'My.Repo_1';
    LvIn.RepoURL := 'https://github.com/some-one/My.Repo_1';
    LvIn.Description := 'tab'#9'and'#13#10'line & '#$5B9E#$73B0;
    LvIn.StarCount := 1234;
    LvIn.CreatedDate := EncodeDate(2026, 12, 16) + EncodeTime(20, 18, 24, 0);

    Assert(LvOut.FromLine(LvIn.ToLine), 'round trip');
    Assert(LvOut.Description = 'tab and  line & '#$5B9E#$73B0, 'control characters');
    Assert(LvOut.StarCount = 1234, 'numbers');
    Assert(Abs(LvOut.CreatedDate - LvIn.CreatedDate) < 1 / SecsPerDay, 'date');

    Assert(not LvOut.FromLine(''), 'empty line');
    LvIn.RepoURL := 'https://github.com/a/b" & calc "';
    Assert(not LvOut.FromLine(LvIn.ToLine), 'command injection');
    LvIn.RepoURL := 'https://example.com/a/b';
    Assert(not LvOut.FromLine(LvIn.ToLine), 'other host');

    Assert(ExtractFileName(ListFileName(cMonthly, cC)) = 'c_c++_monthly.tsv', 'list file');
    Assert(ExtractFileName(AvatarFileName(cAvatarHost + 'u/123?v=4')) = 'u_123_v_4.png', 'avatar file');
    Assert(AvatarFileName('https://example.com/u/123') = '', 'avatar of another host');
    Assert(LanguageFilter(cPascal) = 'language:pascal+', 'language');
    Assert(LanguageFilter(cC) = 'language:c+language:c%2B%2B+', 'C and C++');
    Assert(LanguageFilter(cCSharp) = 'language:c%23+', 'C#');
    Assert(LanguageFilter(cAny) = '', 'any language');

    SetLength(LvList, 12);
    for var I := 0 to High(LvList) do
      LvList[I].StarCount := (I * 5) mod 12 + 1; // 1..12, mixed
    Assert(VisibleCount(LvList, True) = 10, 'top 10 are ten rows');
    Assert(VisibleCount(LvList, False) = 12, 'all rows');
    Assert(VisibleCount(nil, True) = 0, 'no rows');
    SortByStars(LvList, 10, False);
    Assert((LvList[0].StarCount = 12) and (LvList[11].StarCount = 1), 'most stars first');
    SortByStars(LvList, 10, True);
    Assert((LvList[0].StarCount = 3) and (LvList[9].StarCount = 12), 'ascending keeps the top 10');
    SortByStars(LvList, 12, True);
    Assert((LvList[0].StarCount = 1) and (LvList[11].StarCount = 12), 'ascending without top 10');
    Writeln('OK');
  except
    on E: Exception do
    begin
      Writeln(E.Message);
      ExitCode := 1;
    end;
  end;
end.
