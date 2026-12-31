{ ***************************************************}
{   Auhtor: Ali Dehbansiahkarbon(adehban@gmail.com)  }
{   GitHub: https://github.com/AliDehbansiahkarbon   }
{ ***************************************************}

unit WP.GitHub.Constants;

interface

const
  cPluginID = 'WP.GitHubTrendingPlugin';
  cPascal = 'Pascal';
  cC = 'C/C++';
  cSQL = 'SQL';
  cCSharp = 'C#';
  cAny = 'Any';
  // The settings store the index: only append, never reorder
  cLanguages: array[0..10] of string = (cPascal, cC, cSQL, cCSharp, 'Python', 'Rust', 'Java', 'JavaScript',
    'TypeScript', 'Go', cAny);
  cDaily = 'Daily';
  cWeekly = 'Weekly';
  cMonthly = 'Monthly';
  cYearly = 'Yearly';

  cNoDescription = 'No description, website, or topics provided.';
  cFavoriteIsEmpty = 'Favorite list is empty.';

  cGitHubURL = 'https://github.com';
  cAvatarHost = 'https://avatars.githubusercontent.com/';
  cFetcherExe = 'GitHubTrendingFetcher.exe';
  cURL = 'https://api.github.com/search/repositories?q=%languagecreated:%created&sort=stars&order=desc&per_page=100&page=1';
  cBaseKey = '\Software\GithubTrendingsPlugin';
  cSettingsKeyName = 'GithubTrendingsSettings';
  cSettingsPath = '\' + cSettingsKeyName;
  cFontName = 'Segoe UI';
  cFontNameTitle = 'Segoe UI Semibold';
  cFontNameSymbol = 'Segoe UI Symbol';

resourcestring
  cPluginName = 'GitHub Trending Repositories';

implementation

end.
