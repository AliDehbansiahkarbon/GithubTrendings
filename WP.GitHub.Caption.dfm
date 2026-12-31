object CaptionFrame: TCaptionFrame
  Left = 0
  Top = 0
  Width = 480
  Height = 48
  DoubleBuffered = True
  Color = clWindow
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -16
  Font.Name = 'Segoe UI'
  Font.Style = []
  ParentBackground = False
  ParentColor = False
  ParentDoubleBuffered = False
  ParentFont = False
  TabOrder = 0
  object lblTitle: TLabel
    AlignWithMargins = True
    Left = 8
    Top = 0
    Width = 436
    Height = 48
    Margins.Left = 8
    Margins.Top = 0
    Margins.Right = 0
    Margins.Bottom = 0
    Align = alClient
    EllipsisPosition = epEndEllipsis
    ShowAccelChar = False
    Layout = tlCenter
  end
  object ActivityIndicator1: TActivityIndicator
    AlignWithMargins = True
    Left = 444
    Top = 12
    Margins.Left = 0
    Margins.Top = 12
    Margins.Right = 12
    Margins.Bottom = 0
    Align = alRight
    FrameDelay = 30
    IndicatorSize = aisSmall
  end
end
