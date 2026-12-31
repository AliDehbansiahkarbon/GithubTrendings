object MainFrame: TMainFrame
  Left = 0
  Top = 0
  Width = 480
  Height = 560
  DoubleBuffered = True
  Color = clWindow
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  ParentBackground = False
  ParentColor = False
  ParentDoubleBuffered = False
  ParentFont = False
  TabOrder = 0
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 480
    Height = 40
    Align = alTop
    BevelOuter = bvNone
    ParentColor = True
    TabOrder = 0
    object Btn_LoadRepositories: TButton
      AlignWithMargins = True
      Left = 6
      Top = 6
      Width = 92
      Height = 28
      Margins.Left = 6
      Margins.Top = 6
      Margins.Right = 0
      Margins.Bottom = 6
      Align = alLeft
      Caption = 'Daily'
      DropDownMenu = PopupMenuPeriod
      Style = bsSplitButton
      TabOrder = 0
      OnClick = DropDownClick
    end
    object Btn_ChangeLanguage: TButton
      AlignWithMargins = True
      Left = 104
      Top = 6
      Width = 100
      Height = 28
      Margins.Left = 6
      Margins.Top = 6
      Margins.Right = 0
      Margins.Bottom = 6
      Align = alLeft
      Caption = 'Pascal'
      DropDownMenu = PopupMenuLanguage
      Style = bsSplitButton
      TabOrder = 1
      OnClick = DropDownClick
    end
    object btnSort: TSpeedButton
      AlignWithMargins = True
      Left = 352
      Top = 6
      Width = 30
      Height = 28
      Hint = 'Sort asc/desc by star count'
      Margins.Left = 0
      Margins.Top = 6
      Margins.Right = 2
      Margins.Bottom = 6
      Align = alRight
      Caption = #59211
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Segoe MDL2 Assets'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      OnClick = btnSortClick
    end
    object btnReload: TSpeedButton
      AlignWithMargins = True
      Left = 384
      Top = 6
      Width = 30
      Height = 28
      Hint = 'Reload'
      Margins.Left = 0
      Margins.Top = 6
      Margins.Right = 2
      Margins.Bottom = 6
      Align = alRight
      Caption = #59180
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Segoe MDL2 Assets'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      OnClick = btnReloadClick
    end
    object btnFavorite: TSpeedButton
      AlignWithMargins = True
      Left = 416
      Top = 6
      Width = 30
      Height = 28
      Hint = 'Show my favorite list'
      Margins.Left = 0
      Margins.Top = 6
      Margins.Right = 2
      Margins.Bottom = 6
      Align = alRight
      Caption = #60241
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Segoe MDL2 Assets'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      OnClick = btnFavoriteClick
    end
    object btnSetting: TSpeedButton
      AlignWithMargins = True
      Left = 448
      Top = 6
      Width = 30
      Height = 28
      Hint = 'Open settings'
      Margins.Left = 0
      Margins.Top = 6
      Margins.Right = 2
      Margins.Bottom = 6
      Align = alRight
      Caption = #59155
      Flat = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Segoe MDL2 Assets'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      OnClick = btnSettingClick
    end
    object chk_TopTen: TCheckBox
      Left = 216
      Top = 6
      Width = 70
      Height = 28
      Caption = 'Top 10'
      Checked = True
      State = cbChecked
      TabOrder = 2
      OnClick = chk_TopTenClick
    end
  end
  object ControlList1: TControlList
    Left = 0
    Top = 40
    Width = 480
    Height = 492
    Align = alClient
    BorderStyle = bsNone
    ItemMargins.Left = 0
    ItemMargins.Top = 0
    ItemMargins.Right = 0
    ItemMargins.Bottom = 0
    ItemSelectionOptions.HotColorAlpha = 30
    ItemSelectionOptions.SelectedColorAlpha = 40
    ItemSelectionOptions.FocusedColorAlpha = 50
    ParentColor = False
    MarkDisabledItem = False
    PopupMenu = PopupMenuRepoPanel
    TabOrder = 1
    SmoothMouseWheelScrolling = True
    ShowItemHint = True
    OnAfterDrawItem = ControlList1AfterDrawItem
    OnAfterDrawItems = ControlList1AfterDrawItems
    OnBeforeDrawItems = ControlList1BeforeDrawItems
    OnContextPopup = ControlList1ContextPopup
    OnGetItemHint = ControlList1GetItemHint
    OnKeyDown = ControlList1KeyDown
    OnMouseLeave = ControlList1MouseLeave
    OnMouseMove = ControlList1MouseMove
    OnMouseUp = ControlList1MouseUp
  end
  object pnlBottom: TPanel
    Left = 0
    Top = 532
    Width = 480
    Height = 28
    Align = alBottom
    BevelOuter = bvNone
    ParentColor = True
    TabOrder = 2
    object lbl_Status: TLabel
      AlignWithMargins = True
      Left = 12
      Top = 3
      Width = 433
      Height = 22
      Margins.Left = 12
      Align = alClient
      EllipsisPosition = epEndEllipsis
      ParentShowHint = False
      ShowAccelChar = False
      ShowHint = True
      Layout = tlCenter
    end
  end
  object PopupMenuPeriod: TPopupMenu
    Left = 62
    Top = 244
    object mniDaily: TMenuItem
      Caption = 'Daily'
      OnClick = PeriodClick
    end
    object mniWeekly: TMenuItem
      Tag = 1
      Caption = 'Weekly'
      OnClick = PeriodClick
    end
    object mniMonthly: TMenuItem
      Tag = 2
      Caption = 'Monthly'
      OnClick = PeriodClick
    end
    object mniYearly: TMenuItem
      Tag = 3
      Caption = 'Yearly'
      OnClick = PeriodClick
    end
  end
  object PopupMenuLanguage: TPopupMenu
    Left = 62
    Top = 180
  end
  object PopupMenuRepoPanel: TPopupMenu
    Left = 64
    Top = 320
    object mniOpen: TMenuItem
      Caption = 'Open on GitHub'
      OnClick = mniOpenClick
    end
    object mniFavorites: TMenuItem
      Caption = 'Add To Favorites'
      OnClick = mniFavoritesClick
    end
    object mniGitClone: TMenuItem
      Caption = 'Git Clone'
      OnClick = mniGitCloneClick
    end
    object mniGitCloneOpenProject: TMenuItem
      Caption = 'Git Clone && Open Project'
      OnClick = mniGitCloneOpenProjectClick
    end
  end
  object TimerProcess: TTimer
    Enabled = False
    Interval = 200
    OnTimer = TimerProcessTimer
    Left = 200
    Top = 244
  end
  object TimerReveal: TTimer
    Enabled = False
    Interval = 45
    OnTimer = TimerRevealTimer
    Left = 200
    Top = 308
  end
end
