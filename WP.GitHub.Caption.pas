/// The title line of the plugin with the activity indicator, and the see-through background of both frames
unit WP.GitHub.Caption;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.Types, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.WinXCtrls, Vcl.VirtualImage, Vcl.Themes, ToolsAPI.WelcomePage;

type
  TCaptionFrame = class(TFrame)
    lblTitle: TLabel;
    ActivityIndicator1: TActivityIndicator;
  private
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure SetParent(AParent: TWinControl); override;
  end;

/// Paints the part of the welcome page picture that is behind the control, like the IDE's own panels show it.
/// False without the welcome page service, the caller then keeps its plain background.
function PaintBackground(ACanvas: TCanvas; AControl: TControl; const ARect: TRect): Boolean;
function EraseBackground(AControl: TControl; ADC: HDC): Boolean;

implementation

{$R *.dfm}

const
  cBackgroundOpacity = 64; // of the picture, the same as in the IDE's own panels

function PaintBackground(ACanvas: TCanvas; AControl: TControl; const ARect: TRect): Boolean;
var
  LvService: INTAWelcomePageBackgroundService;
begin
  Result := Supports(WelcomePagePluginService, INTAWelcomePageBackgroundService, LvService);
  if Result then
    LvService.PaintBackgroundTo(ACanvas, AControl, ARect,
      ColorToRGB(StyleServices(AControl).GetSystemColor(clWindow)), cBackgroundOpacity);
end;

function EraseBackground(AControl: TControl; ADC: HDC): Boolean;
var
  LvCanvas: TCanvas;
begin
  LvCanvas := TCanvas.Create;
  try
    LvCanvas.Handle := ADC;
    Result := PaintBackground(LvCanvas, AControl, AControl.ClientRect);
    LvCanvas.Handle := 0;
  finally
    LvCanvas.Free;
  end;
end;

{ TCaptionFrame }

/// The IDE's title panel keeps an empty icon slot on the left, without the see-through background
procedure TCaptionFrame.SetParent(AParent: TWinControl);
begin
  inherited;
  if Assigned(AParent) then
    for var I := 0 to AParent.ControlCount - 1 do
      if AParent.Controls[I] is TCustomVirtualImage then
        AParent.Controls[I].Visible := False;
end;

procedure TCaptionFrame.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  if EraseBackground(Self, Message.DC) then
    Message.Result := 1
  else
    inherited;
end;

end.
