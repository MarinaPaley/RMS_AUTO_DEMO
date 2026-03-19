object Form1: TForm1
  Left = 192
  Top = 137
  Width = 332
  Height = 328
  Caption = 'Form1'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnClose = FormClose
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object btnLoad: TButton
    Left = 88
    Top = 64
    Width = 145
    Height = 25
    Caption = #1047#1072#1075#1088#1091#1079#1080#1090#1100' '#1092#1072#1081#1083
    TabOrder = 0
    OnClick = btnLoadClick
  end
  object btnSaveFile: TButton
    Left = 88
    Top = 144
    Width = 145
    Height = 25
    Caption = #1057#1086#1093#1088#1072#1085#1080#1090#1100' '#1074' '#1092#1072#1081#1083
    TabOrder = 2
    OnClick = btnSaveFileClick
  end
  object btnDeleteDuplicates: TButton
    Left = 88
    Top = 104
    Width = 145
    Height = 25
    Caption = #1059#1076#1072#1083#1080#1090#1100' '#1076#1091#1073#1083#1080#1082#1072#1090#1099
    TabOrder = 1
    OnClick = btnDeleteDuplicatesClick
  end
  object dlgOpen1: TOpenDialog
    Filter = 'CSV|*.csv'
    Left = 32
    Top = 16
  end
  object dlgSave1: TSaveDialog
    Left = 72
    Top = 16
  end
end
