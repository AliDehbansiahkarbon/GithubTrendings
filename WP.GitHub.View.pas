{ ***************************************************}
{   Auhtor: Ali Dehbansiahkarbon(adehban@gmail.com)  }
{   GitHub: https://github.com/AliDehbansiahkarbon   }
{ ***************************************************}

unit WP.GitHub.View;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI, System.SysUtils, System.Classes, System.Types,
  System.Math, System.StrUtils, System.IOUtils, System.UITypes, System.Generics.Collections,
  System.Generics.Defaults,
  System.Win.Registry, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Menus,
  Vcl.WinXCtrls, Vcl.Themes, Vcl.GraphUtil, Vcl.ControlList, Vcl.Buttons, ToolsAPI,
  WP.GitHub.Helper, WP.GitHub.Constants, WP.GitHub.Setting, WP.GitHub.Repository, WP.GitHub.Caption;

type
  TStyleNotifier = class(TNotifierObject, INTAIDEThemingServicesNotifier)
  private
    procedure ChangingTheme;
    procedure ChangedTheme;
  end;

  /// The control behind the lists of the IDE's own welcome page panels. It never erases its background
  /// and paints from a bitmap, so it does not flicker. Its smooth scrolling is only 12 pixels per notch.
  TControlList = class(Vcl.ControlList.TControlList)
  private
    procedure WMMouseWheel(var Message: TWMMouseWheel); message WM_MOUSEWHEEL;
  end;

  TRowPart = (rpNone, rpTitle, rpAvatar, rpFavorite);
  TRowFont = (rfTitle, rfText, rfInfo, rfSymbol, rfFavorite);

  TMainFrame = class(TFrame)
    PopupMenuPeriod: TPopupMenu;
    mniDaily: TMenuItem;
    mniWeekly: TMenuItem;
    mniMonthly: TMenuItem;
    pnlBottom: TPanel;
    Btn_LoadRepositories: TButton;
    mniYearly: TMenuItem;
    lbl_Status: TLabel;
    Btn_ChangeLanguage: TButton;
    PopupMenuLanguage: TPopupMenu;
    ControlList1: TControlList;
    PopupMenuRepoPanel: TPopupMenu;
    mniOpen: TMenuItem;
    mniFavorites: TMenuItem;
    mniGitClone: TMenuItem;
    pnlTop: TPanel;
    btnReload: TSpeedButton;
    btnSetting: TSpeedButton;
    btnFavorite: TSpeedButton;
    chk_TopTen: TCheckBox;
    mniGitCloneOpenProject: TMenuItem;
    TimerProcess: TTimer;
    TimerReveal: TTimer;
    btnSort: TSpeedButton;
    procedure DropDownClick(Sender: TObject);
    procedure PeriodClick(Sender: TObject);
    procedure LanguageClick(Sender: TObject);
    procedure chk_TopTenClick(Sender: TObject);
    procedure mniOpenClick(Sender: TObject);
    procedure mniFavoritesClick(Sender: TObject);
    procedure mniGitCloneClick(Sender: TObject);
    procedure btnSettingClick(Sender: TObject);
    procedure btnReloadClick(Sender: TObject);
    procedure btnFavoriteClick(Sender: TObject);
    procedure mniGitCloneOpenProjectClick(Sender: TObject);
    procedure TimerProcessTimer(Sender: TObject);
    procedure TimerRevealTimer(Sender: TObject);
    procedure btnSortClick(Sender: TObject);
    procedure ControlList1AfterDrawItem(AIndex: Integer; ACanvas: TCanvas; ARect: TRect; AState: TOwnerDrawState);
    procedure ControlList1AfterDrawItems(ACanvas: TCanvas; ARect: TRect);
    procedure ControlList1BeforeDrawItems(ACanvas: TCanvas; ARect: TRect);
    procedure ControlList1GetItemHint(const AIndex: Integer; var AHint: string);
    procedure ControlList1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ControlList1MouseLeave(Sender: TObject);
    procedure ControlList1MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ControlList1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ControlList1ContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
  private
    FTitle: TCaptionFrame;
    FStylingNotifierIndex: Integer;
    FPeriod: string;
    FLanguage: string;
    FRepositories: TArray<TRepository>;
    FFavorites: TDictionary<string, string>; // repository URL -> registry key name
    FAvatars: TObjectDictionary<string, TGraphic>;
    FShowFavorites: Boolean;
    FMessage: string;
    FDescriptionLines: Integer;
    FSortAscending: Boolean;
    FRowCount: Integer;
    FRevealed: Integer; // rows shown so far while they appear one by one
    FRevealNew: Boolean; // the list that is being fetched has to appear one by one
    FRowWidth: Integer;
    FMenuRepository: TRepository; // a copy, the list may be replaced while the menu is open
    FHoverIndex: Integer;
    FHoverPart: TRowPart;
    FFetch: THandle;
    FFetchStarted: UInt64;
    FFetchIsList: Boolean;
    FLoading: Boolean; // waiting for the list itself, the avatars come later
    FListTime: TDateTime;
    FClone: THandle;
    FCloneFolder: string;
    procedure RefreshList;
    procedure ShowFavorites;
    procedure StopFetch;
    procedure StartFetch(const AArguments: string);
    procedure CheckFetch;
    procedure ShowFailure(const AMessage: string);
    procedure CheckClone;
    procedure UpdateButtons;
    procedure UpdateStatus;
    procedure UpdateToolbar;
    procedure UpdateRows;
    procedure SortRows;
    procedure StartReveal;
    procedure LoadList;
    function ListFile: string;
    function LoadFavorites: TArray<TRepository>;
    procedure ToggleFavorite(const ARepository: TRepository);
    procedure OpenURL(const AURL: string);
    procedure OpenRepository(const ARepository: TRepository);
    procedure Clone(AOpenProject: Boolean);
    procedure ApplyTheme;
    procedure SetTitle(AValue: TCaptionFrame);
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    function Px(AValue: Integer): Integer;
    function ColorOf(ASystemColor: TColor): TColor;
    procedure SetFont(ACanvas: TCanvas; AFont: TRowFont);
    function TitleOf(const ARepository: TRepository): string;
    function DescriptionOf(const ARepository: TRepository): string;
    function DescriptionHeight(ACanvas: TCanvas; const AText: string; AWidth: Integer): Integer;
    function TextLeft: Integer;
    function TextWidth: Integer;
    function PartRect(ACanvas: TCanvas; AIndex: Integer; APart: TRowPart): TRect;
    function PartAt(AIndex, X, Y: Integer): TRowPart;
    procedure SetHover(AIndex: Integer; APart: TRowPart);
    procedure DrawAvatar(ACanvas: TCanvas; const ARect: TRect; const ARepository: TRepository);
  protected
    procedure ChangeScale(M, D: Integer; isDpiChange: Boolean); override;
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    /// The title line above this frame, it shows the activity indicator
    property Title: TCaptionFrame read FTitle write SetTitle;
  end;

var
  MainFrame: TMainFrame;

implementation

{$R *.dfm}

const
  // Sizes for 96 DPI, always used through Px.
  cToolbarHeight = 40;
  cToolbarMargin = 6;
  cToolbarWidth = 424; // needed to show everything in one row
  cPadding = 12;
  cGap = 4;
  cAvatarSize = 40;
  cFavoriteSize = 28;
  cTopCount = 10;
  cWheelFactor = 8;
  cMaxDescriptionLines = 2;
  cFetchTimeout = 60000;

  cGlyphReload = #$E72C;
  cGlyphStop = #$E711;
  cGlyphUp = #$E74A;
  cGlyphDown = #$E74B;
  cGlyphHeart = #$EB51;
  cGlyphHeartFilled = #$EB52;

  cPeriods: array[0..3] of string = (cDaily, cWeekly, cMonthly, cYearly);

{ TControlList }

procedure TControlList.WMMouseWheel(var Message: TWMMouseWheel);
begin
  Message.WheelDelta := EnsureRange(MulDiv(Message.WheelDelta * cWheelFactor, CurrentPPI, 96), Low(SmallInt), High(SmallInt));
  inherited;
end;

{ TMainFrame }

constructor TMainFrame.Create(AOwner: TComponent);
var
  LvThemingServices: IOTAIDEThemingServices;
begin
  FHoverIndex := -1;
  FRevealed := MaxInt;
  FStylingNotifierIndex := -1;
  FFavorites := TDictionary<string, string>.Create;
  FAvatars := TObjectDictionary<string, TGraphic>.Create([doOwnsValues]);
  inherited;

  if Supports(BorlandIDEServices, IOTAIDEThemingServices, LvThemingServices) then
    FStylingNotifierIndex := LvThemingServices.AddNotifier(TStyleNotifier.Create);
  ApplyTheme;

  for var I := 0 to High(cLanguages) do
  begin
    var LvItem := TMenuItem.Create(Self);
    LvItem.Caption := cLanguages[I];
    LvItem.Tag := I;
    LvItem.OnClick := LanguageClick;
    PopupMenuLanguage.Items.Add(LvItem);
  end;

  FPeriod := cPeriods[Min(TSingletonSettings.Instance.DefaultPeriodIndex, High(cPeriods))];
  FLanguage := cLanguages[Min(TSingletonSettings.Instance.DefaultLanguageIndex, High(cLanguages))];
  LoadFavorites;

  if TSingletonSettings.Instance.StartupLoad then
    RefreshList
  else
    ShowFavorites;
end;

destructor TMainFrame.Destroy;
var
  LvThemingServices: IOTAIDEThemingServices;
begin
  Destroying; // UpdateButtons checks it
  if MainFrame = Self then
    MainFrame := nil;
  if (FStylingNotifierIndex <> -1) and Supports(BorlandIDEServices, IOTAIDEThemingServices, LvThemingServices) then
    LvThemingServices.RemoveNotifier(FStylingNotifierIndex);
  StopFetch;
  if FClone <> 0 then
    CloseHandle(FClone); // git itself keeps running
  inherited;
  FAvatars.Free;
  FFavorites.Free;
end;

procedure TMainFrame.ApplyTheme;
var
  LvThemingServices: IOTAIDEThemingServices;
begin
  if Supports(BorlandIDEServices, IOTAIDEThemingServices, LvThemingServices) then
  begin
    LvThemingServices.ApplyTheme(Self);
    if Assigned(FTitle) then
      LvThemingServices.ApplyTheme(FTitle);
  end;

  ControlList1.Invalidate;
end;

/// Also reached by the toolbar and the status bar, they are transparent and ask their parent
procedure TMainFrame.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  if EraseBackground(Self, Message.DC) then
    Message.Result := 1
  else
    inherited;
end;

procedure TMainFrame.SetTitle(AValue: TCaptionFrame);
begin
  FTitle := AValue;
  ApplyTheme;
  UpdateButtons;
end;

{$REGION 'Fetcher process'}

function TMainFrame.ListFile: string;
begin
  Result := ListFileName(FPeriod, FLanguage);
end;

procedure TMainFrame.RefreshList;
begin
  // A reload keeps the current rows until the new ones arrive
  FRevealNew := not FShowFavorites and (ControlList1.ItemCount > 0);
  FShowFavorites := False;
  FRepositories := [];
  FListTime := 0;
  FMessage := 'Loading...';
  LoadList; // the previous result, until the new one arrives
  UpdateRows;
  if FRepositories = nil then
    FRevealNew := True
  else if not FRevealNew then
    StartReveal;
  FFetchIsList := True;
  StartFetch(Format('list %s %s', [FPeriod, FLanguage]));
end;

procedure TMainFrame.ShowFavorites;
var
  LvURLs: string;
begin
  FShowFavorites := True;
  FRepositories := LoadFavorites;
  FMessage := cFavoriteIsEmpty;
  SortRows;
  UpdateRows;

  for var LvRepository in FRepositories do
  begin
    var LvFile := AvatarFileName(LvRepository.AvatarUrl);
    if (LvFile <> '') and not FileExists(LvFile) then
      LvURLs := LvURLs + ' "' + LvRepository.AvatarUrl.Replace('"', '') + '"';
  end;

  FFetchIsList := False;
  if LvURLs <> '' then
    StartFetch('avatars' + LvURLs)
  else
    StopFetch;
end;

procedure TMainFrame.StartFetch(const AArguments: string);
begin
  StopFetch;
  try
    FFetch := TGitHubHelper.StartFetcher(AArguments);
    FFetchStarted := GetTickCount64;
  except
    on E: Exception do
      FMessage := E.Message;
  end;
  FLoading := FFetchIsList and (FFetch <> 0);
  UpdateButtons;
  UpdateStatus;
  if FFetch = 0 then
  begin
    lbl_Status.Caption := FMessage;
    ControlList1.Invalidate;
  end;
end;

procedure TMainFrame.StopFetch;
begin
  if FFetch <> 0 then
  begin
    TerminateProcess(FFetch, 1); // safe, results are only ever renamed into place
    CloseHandle(FFetch);
    FFetch := 0;
  end;
  FLoading := False;
  UpdateButtons;
  UpdateStatus;
end;

procedure TMainFrame.LoadList;
var
  LvTime: TDateTime;
begin
  if not FileAge(ListFile, LvTime) or (LvTime = FListTime) then
    Exit;
  try
    FRepositories := LoadRepositories(ListFile);
    FListTime := LvTime;
    FMessage := 'No repositories found for this period.';
    SortRows;
    UpdateRows;
  except
    on E: EStreamError do; // the fetcher is replacing it, the next tick tries again
  end;
end;

procedure TMainFrame.CheckFetch;
var
  LvFinished: Boolean;
  LvExitCode: DWORD;
begin
  LvFinished := WaitForSingleObject(FFetch, 0) = WAIT_OBJECT_0; // before reading its results
  if FFetchIsList then
  begin
    var LvOldTime := FListTime;
    LoadList;
    if FListTime <> LvOldTime then
    begin
      FLoading := False;
      if FRevealNew then
        StartReveal;
      FRevealNew := False;
    end;
    UpdateStatus;
  end;
  ControlList1.Invalidate; // avatars arrive one by one

  if LvFinished then
  begin
    LvExitCode := 1;
    GetExitCodeProcess(FFetch, LvExitCode);
    StopFetch;
    if FFetchIsList and (LvExitCode <> 0) then
    begin
      if (LvExitCode = 1) and FileExists(ListFile + '.err') then
        ShowFailure(TFile.ReadAllText(ListFile + '.err', TEncoding.UTF8))
      else
        ShowFailure('The fetcher stopped unexpectedly.');
    end;
  end
  else if GetTickCount64 - FFetchStarted > cFetchTimeout then
  begin
    var LvLoading := FLoading;
    StopFetch;
    if LvLoading then // otherwise only some avatars are missing
      ShowFailure('GitHub did not answer in time.');
  end;
end;

procedure TMainFrame.ShowFailure(const AMessage: string);
begin
  FMessage := AMessage;
  lbl_Status.Caption := AMessage;
  if FRepositories <> nil then
    lbl_Status.Caption := AMessage + ' Showing the list from ' + FormatDateTime('dd.mm.yyyy hh:nn', FListTime) + '.';
  lbl_Status.Hint := lbl_Status.Caption;
  ControlList1.Invalidate;
end;

procedure TMainFrame.CheckClone;
var
  LvExitCode: DWORD;
begin
  if WaitForSingleObject(FClone, 0) <> WAIT_OBJECT_0 then
    Exit;
  LvExitCode := 1;
  GetExitCodeProcess(FClone, LvExitCode);
  CloseHandle(FClone);
  FClone := 0;
  UpdateButtons;
  if LvExitCode = 0 then
    TGitHubHelper.OpenProjectInIDE(FCloneFolder);
end;

procedure TMainFrame.TimerProcessTimer(Sender: TObject);
begin
  if FFetch <> 0 then
    CheckFetch;
  if FClone <> 0 then
    CheckClone;
end;

{$ENDREGION}

{$REGION 'Toolbar'}

procedure TMainFrame.UpdateButtons;
var
  LvColor: TActivityIndicatorColor;
begin
  TimerProcess.Enabled := (FFetch <> 0) or (FClone <> 0);
  if csDestroying in ComponentState then
    Exit; // the indicator paints itself when it stops, without a window that is an access violation
  // Not in ApplyTheme: the constructor calls it before the frame has a parent, and with it the IDE's style
  if ColorIsBright(ColorOf(clWindow)) then
    LvColor := aicBlack
  else
    LvColor := aicWhite;
  if Assigned(FTitle) then
  begin
    FTitle.ActivityIndicator1.IndicatorColor := LvColor;
    FTitle.ActivityIndicator1.Visible := FFetch <> 0;
    FTitle.ActivityIndicator1.Animate := FFetch <> 0;
  end;
  mniGitCloneOpenProject.Enabled := FClone = 0;

  btnReload.Caption := IfThen(FFetch <> 0, cGlyphStop, cGlyphReload);
  btnReload.Hint := IfThen(FFetch <> 0, 'Stop', 'Reload');
  btnSort.Caption := IfThen(FSortAscending, cGlyphUp, cGlyphDown);
  btnFavorite.Caption := IfThen(FShowFavorites, cGlyphHeartFilled, cGlyphHeart);
  btnFavorite.Hint := IfThen(FShowFavorites, 'Back to the trending list', 'Show my favorite list');
  Btn_LoadRepositories.Caption := FPeriod;
  Btn_ChangeLanguage.Caption := FLanguage;
end;

procedure TMainFrame.UpdateStatus;
begin
  if FLoading then
    lbl_Status.Caption := Format('Loading from GitHub... %d s', [(GetTickCount64 - FFetchStarted) div 1000])
  else if FRepositories = nil then
    lbl_Status.Caption := ''
  else if FShowFavorites then
    lbl_Status.Caption := Format('%d favorites', [FRowCount])
  else
    lbl_Status.Caption := Format('%d of %d repositories, updated %s',
      [FRowCount, Length(FRepositories), FormatDateTime('dd.mm.yyyy hh:nn', FListTime)]);
  lbl_Status.Hint := lbl_Status.Caption;
end;

procedure TMainFrame.btnReloadClick(Sender: TObject);
begin
  if FFetch <> 0 then
  begin
    StopFetch;
    if FRepositories = nil then
      FMessage := 'Stopped.';
    ControlList1.Invalidate;
  end
  else if FShowFavorites then
    ShowFavorites
  else
    RefreshList;
end;

procedure TMainFrame.btnFavoriteClick(Sender: TObject);
begin
  if FShowFavorites then
    RefreshList
  else
  begin
    ShowFavorites;
    StartReveal;
  end;
end;

procedure TMainFrame.btnSettingClick(Sender: TObject);
begin
  Frm_Settings := TFrm_Settings.Create(nil);
  try
    TSingletonSettings.RegisterFormClassForTheming(TFrm_Settings, Frm_Settings);
    Frm_Settings.Position := poMainFormCenter;
    Frm_Settings.ShowModal;
  finally
    FreeAndNil(Frm_Settings);
  end;
end;

procedure TMainFrame.DropDownClick(Sender: TObject);
begin
  var LvButton := TButton(Sender);
  var LvPoint := LvButton.ClientToScreen(Point(0, LvButton.Height));
  LvButton.DropDownMenu.Popup(LvPoint.X, LvPoint.Y);
end;

procedure TMainFrame.PeriodClick(Sender: TObject);
begin
  FPeriod := cPeriods[TMenuItem(Sender).Tag];
  ControlList1.ItemCount := 0; // back to the top
  RefreshList;
end;

procedure TMainFrame.LanguageClick(Sender: TObject);
begin
  FLanguage := cLanguages[TMenuItem(Sender).Tag];
  ControlList1.ItemCount := 0; // back to the top
  RefreshList;
end;

procedure TMainFrame.btnSortClick(Sender: TObject);
begin
  FSortAscending := not FSortAscending;
  UpdateButtons;
  SortRows;
  UpdateRows;
  StartReveal;
end;

procedure TMainFrame.chk_TopTenClick(Sender: TObject);
begin
  SortRows;
  UpdateRows;
end;

{$ENDREGION}

{$REGION 'Rows'}

function TMainFrame.Px(AValue: Integer): Integer;
begin
  Result := MulDiv(AValue, ControlList1.CurrentPPI, 96);
end;

function TMainFrame.ColorOf(ASystemColor: TColor): TColor;
begin
  Result := StyleServices(ControlList1).GetSystemColor(ASystemColor);
  Result := ColorToRGB(Result);
end;

procedure TMainFrame.SetFont(ACanvas: TCanvas; AFont: TRowFont);
const
  cNames: array[TRowFont] of string = (cFontNameTitle, cFontName, cFontName, cFontNameSymbol, cFontNameSymbol);
  cHeights: array[TRowFont] of Integer = (17, 15, 13, 14, 20);
begin
  ACanvas.Font.Name := cNames[AFont];
  ACanvas.Font.Height := -Px(cHeights[AFont]);
  ACanvas.Font.Style := [];
end;

function TMainFrame.TitleOf(const ARepository: TRepository): string;
begin
  Result := ARepository.Author + ' / ' + ARepository.RepoName;
end;

function TMainFrame.DescriptionOf(const ARepository: TRepository): string;
begin
  Result := IfThen(ARepository.Description = '', cNoDescription, ARepository.Description);
end;

function TMainFrame.DescriptionHeight(ACanvas: TCanvas; const AText: string; AWidth: Integer): Integer;
var
  LvRect: TRect;
begin
  SetFont(ACanvas, rfText);
  LvRect := Rect(0, 0, Max(AWidth, 1), 0);
  DrawText(ACanvas.Handle, AText, -1, LvRect, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
  Result := LvRect.Height;
end;

function TMainFrame.TextLeft: Integer;
begin
  Result := Px(cPadding + cAvatarSize + cPadding);
end;

function TMainFrame.TextWidth: Integer;
begin
  Result := FRowWidth - Px(cPadding + cFavoriteSize + cGap) - TextLeft;
end;

procedure TMainFrame.SortRows;
var
  LvCount: Integer;
begin
  TArray.Sort<TRepository>(FRepositories, TComparer<TRepository>.Construct(
    function(const ALeft, ARight: TRepository): Integer
    begin
      Result := ARight.StarCount - ALeft.StarCount;
      if Result = 0 then
        Result := CompareText(ALeft.RepoURL, ARight.RepoURL);
    end));
  if not FSortAscending then
    Exit;

  // The top 10 stay the ones with the most stars, only their order changes
  LvCount := Length(FRepositories);
  if chk_TopTen.Checked and not FShowFavorites then
    LvCount := Min(LvCount, cTopCount);
  for var I := 0 to LvCount div 2 - 1 do
  begin
    var LvRepository := FRepositories[I];
    FRepositories[I] := FRepositories[LvCount - 1 - I];
    FRepositories[LvCount - 1 - I] := LvRepository;
  end;
end;

/// Lets the rows appear one by one from the top
procedure TMainFrame.StartReveal;
begin
  ControlList1.ItemCount := 0; // back to the top
  FRevealed := 1;
  ControlList1.ItemCount := Min(FRowCount, FRevealed);
  TimerReveal.Enabled := True;
end;

procedure TMainFrame.TimerRevealTimer(Sender: TObject);
begin
  Inc(FRevealed);
  // The rows below the visible part need no animation
  if (FRevealed >= FRowCount) or (FRevealed * ControlList1.ItemHeight > ControlList1.Height) then
  begin
    FRevealed := MaxInt;
    TimerReveal.Enabled := False;
  end;
  ControlList1.ItemCount := Min(FRowCount, FRevealed);
end;

/// The only place that decides the row height. It depends on the final width and the DPI,
/// so it runs again whenever one of them changes.
procedure TMainFrame.UpdateRows;
var
  LvBitmap: TBitmap;
  LvCount, LvLong, LvLineHeight, LvHeight: Integer;
begin
  LvCount := Length(FRepositories);
  if chk_TopTen.Checked and not FShowFavorites then
    LvCount := Min(LvCount, cTopCount);
  FRowCount := LvCount;

  // Always without the scroll bar, so that its appearance does not change the text
  FRowWidth := ControlList1.Width - GetSystemMetrics(SM_CXVSCROLL);
  LvBitmap := TBitmap.Create;
  try
    LvLineHeight := DescriptionHeight(LvBitmap.Canvas, 'Wg', MaxInt);
    LvLong := 0;
    for var I := 0 to LvCount - 1 do
      if DescriptionHeight(LvBitmap.Canvas, DescriptionOf(FRepositories[I]), TextWidth) > LvLineHeight then
        Inc(LvLong);
    // All rows have the same height, so a few long descriptions must not leave gaps in all the others
    FDescriptionLines := IfThen((LvLong > 0) and (LvLong * 2 >= LvCount), cMaxDescriptionLines, 1);

    LvHeight := Px(cPadding) * 2 + Px(cGap) * 2 + FDescriptionLines * LvLineHeight;
    SetFont(LvBitmap.Canvas, rfTitle);
    Inc(LvHeight, LvBitmap.Canvas.TextHeight('Wg'));
    SetFont(LvBitmap.Canvas, rfInfo);
    Inc(LvHeight, LvBitmap.Canvas.TextHeight('Wg'));
  finally
    LvBitmap.Free;
  end;

  ControlList1.ItemHeight := LvHeight;
  ControlList1.ItemCount := Min(FRowCount, FRevealed);
  ControlList1.Invalidate;
  UpdateStatus;
end;

/// A narrow panel gets a second row for the check box and the icons
procedure TMainFrame.UpdateToolbar;
var
  LvExtra: Integer;
begin
  LvExtra := IfThen(Width < Px(cToolbarWidth), Px(cToolbarHeight), 0);
  pnlTop.Height := Px(cToolbarHeight) + LvExtra;
  Btn_LoadRepositories.Margins.Bottom := Px(cToolbarMargin) + LvExtra;
  Btn_ChangeLanguage.Margins.Bottom := Px(cToolbarMargin) + LvExtra;
  for var LvButton in [btnSort, btnReload, btnFavorite, btnSetting] do
    LvButton.Margins.Top := Px(cToolbarMargin) + LvExtra;
  chk_TopTen.Top := Px(cToolbarMargin) + LvExtra;
  chk_TopTen.Left := Px(cPadding);
  if LvExtra = 0 then
    chk_TopTen.Left := Btn_ChangeLanguage.Left + Btn_ChangeLanguage.Width + Px(cPadding);
end;

procedure TMainFrame.Resize;
begin
  inherited;
  if Assigned(ControlList1) and not (csLoading in ComponentState) then
  begin
    UpdateToolbar;
    UpdateRows;
  end;
end;

procedure TMainFrame.ChangeScale(M, D: Integer; isDpiChange: Boolean);
begin
  inherited;
  if Assigned(ControlList1) and not (csLoading in ComponentState) then
  begin
    UpdateToolbar;
    UpdateRows;
  end;
end;

/// Relative to the row
function TMainFrame.PartRect(ACanvas: TCanvas; AIndex: Integer; APart: TRowPart): TRect;
begin
  Result := TRect.Empty;
  case APart of
    rpAvatar:
      Result := Bounds(Px(cPadding), Px(cPadding), Px(cAvatarSize), Px(cAvatarSize));
    rpFavorite:
      Result := Bounds(FRowWidth - Px(cPadding + cFavoriteSize), Px(cPadding - cGap), Px(cFavoriteSize), Px(cFavoriteSize));
    rpTitle:
      begin
        SetFont(ACanvas, rfTitle);
        var LvTitle := TitleOf(FRepositories[AIndex]);
        ACanvas.TextRect(Result, LvTitle, [tfCalcRect, tfSingleLine, tfNoPrefix]);
        Result := Bounds(TextLeft, Px(cPadding), Min(Result.Width, TextWidth), Result.Height);
      end;
  end;
end;

/// X and Y are relative to the list
function TMainFrame.PartAt(AIndex, X, Y: Integer): TRowPart;
begin
  if (AIndex >= 0) and (AIndex < Length(FRepositories)) then
  begin
    var LvRow := ControlList1.GetItemRect(AIndex);
    for Result := rpTitle to High(TRowPart) do
      if PartRect(ControlList1.Canvas, AIndex, Result).Contains(Point(X - LvRow.Left, Y - LvRow.Top)) then
        Exit;
  end;
  Result := rpNone;
end;

procedure TMainFrame.DrawAvatar(ACanvas: TCanvas; const ARect: TRect; const ARepository: TRepository);
var
  LvFile, LvInitial: string;
  LvImage: TGraphic;
  LvRect: TRect;
begin
  LvFile := AvatarFileName(ARepository.AvatarUrl);
  if not FAvatars.TryGetValue(LvFile, LvImage) and FileExists(LvFile) then
  begin
    LvImage := TWICImage.Create;
    try
      LvImage.LoadFromFile(LvFile);
    except
      FreeAndNil(LvImage); // damaged file: remember that and show the initial
    end;
    FAvatars.Add(LvFile, LvImage);
  end;

  if Assigned(LvImage) then
  begin
    ACanvas.StretchDraw(ARect, LvImage);
    Exit;
  end;

  ACanvas.Pen.Style := psClear;
  ACanvas.Brush.Color := ColorBlendRGB(ColorOf(clWindow), ColorOf(clHighlight), 0.6);
  ACanvas.Ellipse(ARect);
  ACanvas.Pen.Style := psSolid;
  ACanvas.Brush.Style := bsClear;
  SetFont(ACanvas, rfTitle);
  ACanvas.Font.Color := ColorOf(clWindowText);
  LvInitial := UpperCase(Copy(ARepository.Author, 1, 1));
  LvRect := ARect;
  ACanvas.TextRect(LvRect, LvInitial, [tfCenter, tfVerticalCenter, tfSingleLine, tfNoPrefix]);
end;

procedure TMainFrame.ControlList1AfterDrawItem(AIndex: Integer; ACanvas: TCanvas; ARect: TRect;
  AState: TOwnerDrawState);
var
  LvRepository: TRepository;
  LvBack, LvText, LvMuted, LvStar, LvHeart: TColor;
  LvRect: TRect;
  LvValue: string;

  procedure DrawInfo(const ASymbol: string; AColor: TColor; const AText: string);
  begin
    var LvPart := LvRect;
    var LvSymbol := ASymbol;
    if ASymbol <> '' then
    begin
      SetFont(ACanvas, rfSymbol);
      ACanvas.Font.Color := AColor;
      ACanvas.TextRect(LvPart, LvSymbol, [tfVerticalCenter, tfSingleLine, tfNoPrefix]);
      Inc(LvPart.Left, ACanvas.TextWidth(ASymbol) + Px(cGap));
    end;
    var LvCaption := AText;
    SetFont(ACanvas, rfInfo);
    ACanvas.Font.Color := LvMuted;
    ACanvas.TextRect(LvPart, LvCaption, [tfVerticalCenter, tfSingleLine, tfNoPrefix, tfEndEllipsis]);
    LvRect.Left := LvPart.Left + ACanvas.TextWidth(AText) + Px(cPadding) + Px(cGap);
  end;

begin
  if AIndex >= Length(FRepositories) then
    Exit;

  LvRepository := FRepositories[AIndex];
  LvBack := ColorOf(clWindow);
  LvText := ColorOf(clWindowText);
  LvMuted := ColorBlendRGB(LvText, LvBack, 0.35);
  if ColorIsBright(LvBack) then
  begin
    LvStar := RGB($9A, $67, $00);
    LvHeart := RGB($CF, $22, $2E);
  end
  else
  begin
    LvStar := RGB($E3, $B3, $41);
    LvHeart := RGB($F8, $51, $49);
  end;

  DrawAvatar(ACanvas, PartRect(ACanvas, AIndex, rpAvatar), LvRepository);
  ACanvas.Brush.Style := bsClear;

  // Favorite: always visible when set, otherwise only on the row under the mouse
  if FFavorites.ContainsKey(LvRepository.RepoURL) or (AIndex = FHoverIndex) then
  begin
    LvValue := IfThen(FFavorites.ContainsKey(LvRepository.RepoURL), #$2665, #$2661);
    LvRect := PartRect(ACanvas, AIndex, rpFavorite);
    SetFont(ACanvas, rfFavorite);
    ACanvas.Font.Color := LvHeart;
    ACanvas.TextRect(LvRect, LvValue, [tfCenter, tfVerticalCenter, tfSingleLine, tfNoPrefix]);
  end;

  LvRect := PartRect(ACanvas, AIndex, rpTitle);
  ACanvas.Font.Color := LvText;
  if (AIndex = FHoverIndex) and (FHoverPart = rpTitle) then
    ACanvas.Font.Style := [fsUnderline];
  LvValue := TitleOf(LvRepository);
  ACanvas.TextRect(LvRect, LvValue, [tfSingleLine, tfEndEllipsis, tfNoPrefix]);

  LvValue := DescriptionOf(LvRepository);
  SetFont(ACanvas, rfText);
  ACanvas.Font.Color := LvMuted;
  LvRect := Bounds(TextLeft, LvRect.Bottom + Px(cGap), TextWidth, DescriptionHeight(ACanvas, LvValue, TextWidth));
  LvRect.Height := Min(LvRect.Height, FDescriptionLines * ACanvas.TextHeight('Wg'));
  // DT_EDITCONTROL drops a partly visible last line, DT_END_ELLIPSIS marks the cut
  DrawText(ACanvas.Handle, LvValue, -1, LvRect, DT_WORDBREAK or DT_NOPREFIX or DT_END_ELLIPSIS or DT_EDITCONTROL);

  SetFont(ACanvas, rfInfo);
  LvRect := Bounds(LvRect.Left, LvRect.Bottom + Px(cGap), LvRect.Width, ACanvas.TextHeight('Wg'));
  DrawInfo(#$2605, LvStar, FormatFloat('#,##0', LvRepository.StarCount));
  DrawInfo(#$2442, LvMuted, FormatFloat('#,##0', LvRepository.ForkCount));
  DrawInfo(#$2299, LvMuted, FormatFloat('#,##0', LvRepository.IssuCount));
  if (FShowFavorites or (FLanguage = cAny)) and (LvRepository.Language <> '') then
    DrawInfo('', LvMuted, LvRepository.Language);
  DrawInfo('', LvMuted, 'Created ' + FormatDateTime('dd.mm.yyyy', LvRepository.CreatedDate));

  ACanvas.Pen.Color := ColorBlendRGB(LvBack, LvText, 0.12);
  ACanvas.MoveTo(TextLeft, ARect.Bottom - 1);
  ACanvas.LineTo(FRowWidth - Px(cPadding), ARect.Bottom - 1);
end;

procedure TMainFrame.ControlList1BeforeDrawItems(ACanvas: TCanvas; ARect: TRect);
begin
  PaintBackground(ACanvas, ControlList1, ARect);
end;

procedure TMainFrame.ControlList1AfterDrawItems(ACanvas: TCanvas; ARect: TRect);
begin
  if ControlList1.ItemCount > 0 then
    Exit;
  SetFont(ACanvas, rfText);
  ACanvas.Font.Color := ColorOf(clWindowText);
  ACanvas.Brush.Style := bsClear;
  ARect.Inflate(-Px(cPadding), -Px(cPadding) * 2);
  DrawText(ACanvas.Handle, FMessage, -1, ARect, DT_CENTER or DT_WORDBREAK or DT_NOPREFIX);
end;

procedure TMainFrame.ControlList1GetItemHint(const AIndex: Integer; var AHint: string);
begin
  // Only when the row could not show all of it
  if AIndex >= Length(FRepositories) then
    Exit;
  var LvText := DescriptionOf(FRepositories[AIndex]);
  if DescriptionHeight(ControlList1.Canvas, LvText, TextWidth) >
    FDescriptionLines * DescriptionHeight(ControlList1.Canvas, 'Wg', MaxInt) then
    AHint := LvText;
end;

procedure TMainFrame.SetHover(AIndex: Integer; APart: TRowPart);
begin
  if (AIndex = FHoverIndex) and (APart = FHoverPart) then
    Exit;
  FHoverIndex := AIndex;
  FHoverPart := APart;
  if APart = rpNone then
    ControlList1.Cursor := crDefault
  else
    ControlList1.Cursor := crHandPoint;
  ControlList1.Invalidate;
end;

procedure TMainFrame.ControlList1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  LvRow: TRect;
begin
  var LvIndex := ControlList1.ItemAtPos(X, Y, LvRow);
  SetHover(LvIndex, PartAt(LvIndex, X, Y));
end;

procedure TMainFrame.ControlList1MouseLeave(Sender: TObject);
begin
  SetHover(-1, rpNone);
end;

procedure TMainFrame.ControlList1MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  LvRow: TRect;
begin
  var LvIndex := ControlList1.ItemAtPos(X, Y, LvRow);
  if Button = mbLeft then
    case PartAt(LvIndex, X, Y) of
      rpTitle: OpenRepository(FRepositories[LvIndex]);
      rpAvatar: OpenURL(cGitHubURL + '/' + FRepositories[LvIndex].Author);
      rpFavorite: ToggleFavorite(FRepositories[LvIndex]);
    end;
end;

procedure TMainFrame.ControlList1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (ControlList1.ItemIndex >= 0) then
    OpenRepository(FRepositories[ControlList1.ItemIndex]);
end;

procedure TMainFrame.ControlList1ContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
var
  LvRow: TRect;
begin
  if MousePos <> Point(-1, -1) then // otherwise it was the keyboard
    ControlList1.ItemIndex := ControlList1.ItemAtPos(MousePos.X, MousePos.Y, LvRow);
  Handled := ControlList1.ItemIndex < 0;
  if not Handled then
  begin
    FMenuRepository := FRepositories[ControlList1.ItemIndex];
    mniFavorites.Caption := IfThen(FFavorites.ContainsKey(FMenuRepository.RepoURL),
      'Remove from favorites', 'Add to favorites');
  end;
end;

{$ENDREGION}

{$REGION 'Repository actions'}

procedure TMainFrame.OpenURL(const AURL: string);
begin
  ShellExecute(0, 'open', PChar(AURL), nil, nil, SW_SHOWNORMAL);
end;

procedure TMainFrame.OpenRepository(const ARepository: TRepository);
begin
  OpenURL(ARepository.RepoURL);
end;

procedure TMainFrame.mniOpenClick(Sender: TObject);
begin
  OpenRepository(FMenuRepository);
end;

procedure TMainFrame.mniFavoritesClick(Sender: TObject);
begin
  ToggleFavorite(FMenuRepository);
end;

procedure TMainFrame.mniGitCloneClick(Sender: TObject);
begin
  Clone(False);
end;

procedure TMainFrame.mniGitCloneOpenProjectClick(Sender: TObject);
begin
  Clone(True);
end;

procedure TMainFrame.Clone(AOpenProject: Boolean);
var
  LvFolder: string;
  LvProcess: THandle;
begin
  LvProcess := TGitHubHelper.StartGitClone(FMenuRepository.RepoURL + '.git', FMenuRepository.RepoName, LvFolder);
  if LvProcess = 0 then
    Exit;
  if AOpenProject then
  begin
    FClone := LvProcess;
    FCloneFolder := LvFolder;
    UpdateButtons;
  end
  else
    CloseHandle(LvProcess);
end;

procedure TMainFrame.ToggleFavorite(const ARepository: TRepository);
var
  LvRegistry: TRegistry;
  LvKey: string;
begin
  LvRegistry := TRegistry.Create;
  try
    LvRegistry.RootKey := HKEY_CURRENT_USER;
    if FFavorites.TryGetValue(ARepository.RepoURL, LvKey) then
    begin
      if LvRegistry.DeleteKey(cBaseKey + '\' + LvKey) then
        FFavorites.Remove(ARepository.RepoURL);
    end
    else
    begin
      // With the author, because different authors use the same repository name
      LvKey := ARepository.Author + '/' + ARepository.RepoName;
      if LvRegistry.OpenKey(cBaseKey + '\' + LvKey, True) then
      begin
        LvRegistry.WriteString('RepoName', ARepository.RepoName);
        LvRegistry.WriteString('RepoURL', ARepository.RepoURL);
        LvRegistry.WriteString('Author', ARepository.Author);
        LvRegistry.WriteString('AvatarUrl', ARepository.AvatarUrl);
        LvRegistry.WriteString('Description', ARepository.Description);
        LvRegistry.WriteString('Language', ARepository.Language);
        LvRegistry.WriteInteger('StarCount', ARepository.StarCount);
        LvRegistry.WriteInteger('ForkCount', ARepository.ForkCount);
        LvRegistry.WriteInteger('IssuCount', ARepository.IssuCount);
        LvRegistry.WriteDateTime('CreatedDate', ARepository.CreatedDate);
        FFavorites.Add(ARepository.RepoURL, LvKey);
      end;
    end;
  finally
    LvRegistry.Free;
  end;

  if FShowFavorites then
    ShowFavorites
  else
    ControlList1.Invalidate;
end;

function TMainFrame.LoadFavorites: TArray<TRepository>;
var
  LvRegistry: TRegistry;
  LvRepository: TRepository;
  LvNames: TStringList;
begin
  Result := [];
  FFavorites.Clear;
  LvNames := TStringList.Create;
  LvRegistry := TRegistry.Create(KEY_READ);
  try
    LvRegistry.RootKey := HKEY_CURRENT_USER;
    if not LvRegistry.OpenKeyReadOnly(cBaseKey) then
      Exit;
    LvRegistry.GetKeyNames(LvNames);

    for var LvName in LvNames do
    begin
      if SameText(LvName, cSettingsKeyName) or not LvRegistry.OpenKeyReadOnly(cBaseKey + '\' + LvName) then
        Continue;
      try
        LvRepository := Default(TRepository);
        LvRepository.RepoName := LvRegistry.ReadString('RepoName');
        LvRepository.RepoURL := LvRegistry.ReadString('RepoURL');
        LvRepository.Author := LvRegistry.ReadString('Author');
        LvRepository.AvatarUrl := LvRegistry.ReadString('AvatarUrl');
        LvRepository.Description := LvRegistry.ReadString('Description');
        LvRepository.Language := LvRegistry.ReadString('Language');
        LvRepository.StarCount := LvRegistry.ReadInteger('StarCount');
        LvRepository.ForkCount := LvRegistry.ReadInteger('ForkCount');
        LvRepository.IssuCount := LvRegistry.ReadInteger('IssuCount');
        LvRepository.CreatedDate := LvRegistry.ReadDateTime('CreatedDate');
      except
        on E: ERegistryException do
          Continue; // one damaged entry must not hide the others
      end;
      if LvRepository.IsValid then
      begin
        FFavorites.AddOrSetValue(LvRepository.RepoURL, LvName);
        Result := Result + [LvRepository];
      end;
    end;
  finally
    LvRegistry.Free;
    LvNames.Free;
  end;
end;

{$ENDREGION}

{ TStyleNotifier }

procedure TStyleNotifier.ChangedTheme;
begin
  if Assigned(MainFrame) then
    MainFrame.ApplyTheme;
end;

procedure TStyleNotifier.ChangingTheme;
begin
// Not used.
end;

end.
