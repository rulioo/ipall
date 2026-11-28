object Form1: TForm1
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  Caption = 'IPAll - 本机 IP 地址'
  ClientHeight = 468
  ClientWidth = 648
  Color = clWhite
  Constraints.MinHeight = 360
  Constraints.MinWidth = 480
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Microsoft YaHei UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 17
  object PanelAccent: TPanel
    Left = 0
    Top = 0
    Width = 648
    Height = 5
    Align = alTop
    BevelOuter = bvNone
    Color = 16739119
    ParentBackground = False
    TabOrder = 0
  end
  object LabelTitle: TLabel
    Left = 24
    Top = 22
    Width = 180
    Height = 37
    Caption = '本机 IP 地址'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 3158064
    Font.Height = -27
    Font.Name = 'Microsoft YaHei UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object LabelSub: TLabel
    Left = 26
    Top = 58
    Width = 180
    Height = 17
    Caption = '本机所有网卡的 IPv4 地址'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 8421504
    Font.Height = -12
    Font.Name = 'Microsoft YaHei UI'
    Font.Style = []
    ParentFont = False
  end
  object LabelStatus: TLabel
    Left = 26
    Top = 420
    Width = 120
    Height = 17
    Caption = '正在读取...'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 8421504
    Font.Height = -12
    Font.Name = 'Microsoft YaHei UI'
    Font.Style = []
    ParentFont = False
  end
  object Memo1: TMemo
    Left = 24
    Top = 92
    Width = 600
    Height = 304
    Anchors = [akLeft, akTop, akRight, akBottom]
    BorderStyle = bsSingle
    Color = clWhite
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 3158064
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssBoth
    TabOrder = 1
    WordWrap = False
  end
  object ButtonRefresh: TButton
    Left = 428
    Top = 412
    Width = 92
    Height = 32
    Anchors = [akTop, akRight]
    Caption = '刷新'
    TabOrder = 2
    OnClick = ButtonRefreshClick
  end
  object ButtonCopy: TButton
    Left = 532
    Top = 412
    Width = 92
    Height = 32
    Anchors = [akTop, akRight]
    Caption = '复制全部'
    TabOrder = 3
    OnClick = ButtonCopyClick
  end
end
