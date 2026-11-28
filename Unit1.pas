unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Clipbrd, IPAllCore;

type
  TForm1 = class(TForm)
    PanelAccent: TPanel;
    LabelTitle: TLabel;
    LabelSub: TLabel;
    Memo1: TMemo;
    ButtonRefresh: TButton;
    ButtonCopy: TButton;
    LabelStatus: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure ButtonRefreshClick(Sender: TObject);
    procedure ButtonCopyClick(Sender: TObject);
  private
    FInfos: TLocalIpInfos;
    procedure RefreshList;
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
var
  Name: string;
begin
  Name := LocalComputerName;
  if Name <> '' then
    LabelSub.Caption := '计算机: ' + Name
  else
    LabelSub.Caption := '本机所有网卡的 IPv4 地址';
  RefreshList;
end;

procedure TForm1.RefreshList;
begin
  FInfos := GetLocalIpInfos;
  Memo1.Text := TrimRight(FormatIpList(FInfos, True));
  LabelStatus.Caption := Format('共 %d 个 IP 地址', [Length(FInfos)]);
  ButtonCopy.Enabled := Length(FInfos) > 0;
end;

procedure TForm1.ButtonRefreshClick(Sender: TObject);
begin
  RefreshList;
  LabelStatus.Caption := Format('已刷新，共 %d 个 IP 地址', [Length(FInfos)]);
end;

procedure TForm1.ButtonCopyClick(Sender: TObject);
begin
  Clipboard.AsText := TrimRight(FormatIpList(FInfos, False));
  LabelStatus.Caption := Format('已复制 %d 个 IP 地址', [Length(FInfos)]);
end;

end.
