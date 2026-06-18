object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 370
  ClientWidth = 927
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
    927
    370)
  PixelsPerInch = 96
  TextHeight = 13
  object laConnectionString: TLabel
    Left = 40
    Top = 24
    Width = 89
    Height = 13
    Alignment = taRightJustify
    Caption = 'Connection String:'
  end
  object laUserName: TLabel
    Left = 73
    Top = 51
    Width = 56
    Height = 13
    Alignment = taRightJustify
    Caption = 'User Name:'
  end
  object laPassword: TLabel
    Left = 79
    Top = 78
    Width = 50
    Height = 13
    Alignment = taRightJustify
    Caption = 'Password:'
  end
  object laCryptKeyName: TLabel
    Left = 53
    Top = 123
    Width = 76
    Height = 13
    Alignment = taRightJustify
    Caption = 'CryptKeyName:'
  end
  object laCryptKeyValue: TLabel
    Left = 54
    Top = 150
    Width = 75
    Height = 13
    Alignment = taRightJustify
    Caption = 'CryptKeyValue:'
  end
  object laSQLQuery: TLabel
    Left = 76
    Top = 198
    Width = 53
    Height = 13
    Alignment = taRightJustify
    Caption = 'SQLQuery:'
  end
  object edConnectionString: TEdit
    Left = 135
    Top = 21
    Width = 734
    Height = 21
    Anchors = [akLeft, akTop, akRight]
    AutoSize = False
    TabOrder = 0
    Text = 
      '127.0.0.1/3055:c:\Firebird\5x86\examples\empbuild\CRYPTEDZERO.FD' +
      'B'
  end
  object edUserName: TEdit
    Left = 135
    Top = 48
    Width = 290
    Height = 21
    TabOrder = 1
    Text = 'SYSDBA'
  end
  object edPassword: TEdit
    Left = 135
    Top = 75
    Width = 290
    Height = 21
    TabOrder = 2
    Text = 'masterkey'
  end
  object edCryptKeyName: TEdit
    Left = 135
    Top = 120
    Width = 734
    Height = 21
    Anchors = [akLeft, akTop, akRight]
    AutoSize = False
    TabOrder = 3
    Text = 'ZERO'
  end
  object edCryptKeyValue: TEdit
    Left = 135
    Top = 147
    Width = 734
    Height = 21
    Anchors = [akLeft, akTop, akRight]
    AutoSize = False
    TabOrder = 4
    Text = 
      '0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30' +
      ',0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x3' +
      '0,0x30,0x30,0x30,0x30,0x30,0x30'
  end
  object edSQLQuery: TEdit
    Left = 135
    Top = 195
    Width = 734
    Height = 21
    Anchors = [akLeft, akTop, akRight]
    AutoSize = False
    TabOrder = 5
    Text = 'SELECT RDB$RELATION_NAME FROM RDB$RELATIONS;'
  end
  object btTest: TButton
    Left = 135
    Top = 222
    Width = 266
    Height = 25
    Caption = 'Test'
    TabOrder = 6
    OnClick = btTestClick
  end
  object Memo1: TMemo
    Left = 135
    Top = 264
    Width = 734
    Height = 89
    Anchors = [akLeft, akTop, akRight, akBottom]
    ScrollBars = ssBoth
    TabOrder = 7
  end
end
