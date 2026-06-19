object fmMain: TfmMain
  Left = 0
  Top = 0
  Caption = 'fmMain'
  ClientHeight = 412
  ClientWidth = 556
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  DesignSize = (
    556
    412)
  PixelsPerInch = 96
  TextHeight = 13
  object btActivate: TButton
    Left = 439
    Top = 39
    Width = 109
    Height = 25
    Anchors = [akTop, akRight]
    Caption = 'Activate'
    TabOrder = 1
    OnClick = btActivateClick
  end
  object DBGrid1: TDBGrid
    Left = 0
    Top = 8
    Width = 433
    Height = 404
    Align = alCustom
    Anchors = [akLeft, akTop, akRight, akBottom]
    DataSource = DataSource1
    TabOrder = 4
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'Tahoma'
    TitleFont.Style = []
  end
  object btQuit: TButton
    Left = 439
    Top = 379
    Width = 109
    Height = 25
    Anchors = [akTop, akRight]
    Caption = 'Quit'
    TabOrder = 3
    OnClick = btQuitClick
  end
  object btBeforeConnect: TButton
    Left = 439
    Top = 8
    Width = 109
    Height = 25
    Caption = 'BeforeConnect'
    TabOrder = 0
    OnClick = btBeforeConnectClick
  end
  object btCloseConnection: TButton
    Left = 439
    Top = 70
    Width = 109
    Height = 25
    Caption = 'CloseConnection'
    TabOrder = 2
    OnClick = btCloseConnectionClick
  end
  object pFIBDatabase1: TpFIBDatabase
    DBParams.Strings = (
      'lc_ctype=NONE')
    SQLDialect = 3
    Timeout = 0
    SynchronizeTime = False
    LibraryName = 'c:\Firebird\5x32\fbclient.dll'
    WaitForRestoreConnect = 0
    BeforeConnect = pFIBDatabase1BeforeConnect
    Left = 16
    Top = 136
  end
  object pFIBTransaction1: TpFIBTransaction
    DefaultDatabase = pFIBDatabase1
    Left = 16
    Top = 200
  end
  object pFIBDataSet1: TpFIBDataSet
    SelectSQL.Strings = (
      'select * from rdb$relations')
    Transaction = pFIBTransaction1
    Database = pFIBDatabase1
    Left = 16
    Top = 168
  end
  object DataSource1: TDataSource
    DataSet = pFIBDataSet1
    Left = 16
    Top = 232
  end
end
