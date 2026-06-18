unit uMain;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls;

// Your keys here
const keyRed: array [0..31] of byte  = ($ec,$a1,$52,$f6,$4d,$27,$da,$93,$53,$e5,$48,$86,$b9,$7d,$e2,$8f,$3b,$fa,$b7,$91,$22,$5b,$59,$15,$82,$35,$f5,$30,$1f,$04,$dc,$75);
const keyGreen: array [0..31] of byte = ($00,$d7,$34,$63,$ae,$19,$52,$00,$b8,$84,$a3,$44,$bd,$11,$9f,$72,$e0,$04,$68,$4f,$c4,$89,$3b,$20,$8d,$2a,$a7,$07,$32,$3b,$5e,$74);
const keyBlue: array [0..31] of byte = ($00,$83,$46,$88,$f2,$1d,$2c,$69,$48,$56,$7a,$4a,$0a,$85,$35,$22,$5c,$02,$4f,$65,$b8,$73,$77,$07,$89,$b2,$c6,$04,$da,$e4,$03,$5d);
const keyZero: array [0..31] of byte = ($30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30);
//form2:  0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,0x30,

type
  TCryptKeyValue = array [0..31] of byte;
  PCryptKeyValue = ^TCryptKeyValue;

  TDBCryptKey = record
    Name: AnsiString;
    pValue: PCryptKeyValue;
  end;

  TCryptKeysArray = array of TDBCryptKey;


  TForm1 = class(TForm)
    laConnectionString: TLabel;
    edConnectionString: TEdit;
    laUserName: TLabel;
    edUserName: TEdit;
    laPassword: TLabel;
    edPassword: TEdit;
    laCryptKeyName: TLabel;
    edCryptKeyName: TEdit;
    laCryptKeyValue: TLabel;
    edCryptKeyValue: TEdit;
    laSQLQuery: TLabel;
    edSQLQuery: TEdit;
    btTest: TButton;
    Memo1: TMemo;
    procedure btTestClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

//Access to crypt library functions to communicate with FB server
//extern "C" __declspec(dllexport) int fbcrypt_init(const char* clientPathName);
//function fbcrypt_init(pszClientPathName:Pointer) : integer; stdcall; external 'fbcrypt.dll'; //cdecl //stdcall

//extern "C" __declspec(dllexport) int fbcrypt_key(const char* name, const unsigned char* data, unsigned dl);
//function fbcrypt_key(pszKeyName:Pointer;pKeyValue:Pointer;iKeyLength:Cardinal) : integer; stdcall; external 'fbcrypt.dll'; //'Library.dll';

//extern "C" __declspec(dllexport) int fbcrypt_callback(void* provider); //__declspec(dllexport)
//function fbcrypt_callback(provider:Pointer) : integer; stdcall; external 'fbcrypt.dll';

//from Alex Peshkoff
//fb3 - till Feb 13 2023 - cdecl, after - stdcall
//fb4+  stdcall


const
  CryptLibName = 'fbcrypt.dll';
var
  KeysArray: TCryptKeysArray;
  CryptLibHandle: THandle;
  fbcrypt_init: function(pszClientPathName: Pointer): integer; stdcall = nil;
  fbcrypt_key: function(pszKeyName: Pointer; pKeyValue: Pointer; iKeyLength: Cardinal): integer; stdcall = nil;
  fbcrypt_callback: function(provider: Pointer): integer; stdcall = nil;


implementation

{$R *.dfm}

uses
  IBDatabase,   // TIBDatabase
  IBTable,      // TIBTable
  IBQuery,      // TIBQuery
  IBCustomDataSet,
  IB,
  DBLogDlg;



procedure TForm1.FormCreate(Sender: TObject);
begin
  //for dynamic link
    if CryptLibHandle = 0 then begin
      CryptLibHandle := LoadLibrary(CryptLibName);
      if CryptLibHandle <= 32 then
        RaiseLastOSError;

      fbcrypt_init := GetProcAddress(CryptLibHandle, 'fbcrypt_init');
      fbcrypt_key := GetProcAddress(CryptLibHandle, 'fbcrypt_key');
      fbcrypt_callback := GetProcAddress(CryptLibHandle, 'fbcrypt_callback');
    end;

  SetLength(KeysArray, 1);
  KeysArray[0].Name:='Red';
  KeysArray[0].pValue := @keyRed;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  if CryptLibHandle <> 0 then
    FreeLibrary(CryptLibHandle);
end;




procedure TForm1.btTestClick(Sender: TObject);
var
  Database: TIBDatabase;
  Transaction: TIBTransaction;
  Query: TIBQuery;
  sResult: string;
  i, f, iRowCount:Integer;

  ActiveKeyValue :TCryptKeyValue;
  ActiveKeyName  :ANSIString;

  strKeyValue     :String;
  strBytesLine    :String;
  strByteValues   :TStrings;
  tmpByteArray    :TBytes;
  iTmpValue       :Integer;
begin
  //get key from text to ActiveKeyValue : array [0..31] of byte;
  strKeyValue:=Trim(edCryptKeyValue.Text);
  if (Length(strKeyValue)=32) then begin
    //Key value set directed as text. Here may be: tmpByteArray := TEncoding.ANSI.GetBytes(strKeyValue);
    SetLength(tmpByteArray, Length(strKeyValue));
    if Length(strKeyValue) > 0 then begin
      Move(strKeyValue[1], tmpByteArray[0], Length(strKeyValue));
    end;

    if (Length(tmpByteArray)<>32) then begin
      MessageBox(self.Handle, 'Key value must be 32byte length (ANSI string) or 32bytes array of int', 'Error', MB_OK or MB_ICONERROR);
      abort;
    end;
    for f:=0 to 31 do begin
      ActiveKeyValue[f]:=tmpByteArray[f];
    end;
  end else begin
    //Key values as array of hex codes...
    strByteValues := TStringList.Create;
    try

      strBytesLine := Trim(edCryptKeyValue.Text);
      If strBytesLine[Length(strBytesLine)]=',' then begin
        strBytesLine:=Copy(strBytesLine, 0, Length(strBytesLine)-1);
      end;

      strByteValues.Clear;
      strByteValues.Delimiter       := ',';
      strByteValues.StrictDelimiter := True;
      strByteValues.DelimitedText   := strBytesLine;
      if (strByteValues.Count<>32) then begin
        MessageBox(self.Handle, 'Key value must be 32byte length (ANSI string) or 32bytes array of int', 'Error', MB_OK or MB_ICONERROR);
        abort;
      end;
      for f:=0 to strByteValues.Count-1 do begin
        strKeyValue := UpperCase(Trim(strByteValues.Strings[f]));
        if ( not TryStrToInt(strKeyValue, iTmpValue) ) then begin
          MessageBox(self.Handle, 'Key value must be 32byte length (ANSI string) or 32bytes array of int', 'Error', MB_OK or MB_ICONERROR);
          abort;
        end;
        ActiveKeyValue[f]:=iTmpValue;
      end;
    finally
      FreeAndNil(strByteValues);
    end;
  end;

  //now we have key value in ActiveKeyValue, get keyName:
  ActiveKeyName := Trim(edCryptKeyName.Text);

  SetLength(KeysArray, 1);
  KeysArray[0].Name:=ActiveKeyName;
  KeysArray[0].pValue:=@ActiveKeyValue;


  Database := nil;
  Transaction := nil;
  Query := nil;
  try
    try
      try
        Memo1.Lines.Clear;
        Database := TIBDatabase.Create(nil);
        Database.LoginPrompt := False;
        Transaction := TIBTransaction.Create(nil);
        Query := TIBQuery.Create(nil);

        if (fbcrypt_init(PAnsiChar('gds32.dll')) < 0) then //"gds32.dll" is the only choice for IBX
          raise Exception.Create('fbcrypt_init failed');

        //for each key register it with
        for f := 0 to Length(KeysArray)-1 do begin
          if (fbcrypt_key(PAnsiChar(KeysArray[f].Name), KeysArray[f].pValue, SizeOf(KeysArray[f].pValue^)) < 0) then
            raise Exception.Create('fbcrypt_key failed');
        end;

        if (fbcrypt_callback(nil) < 0) then
          raise Exception.Create('fbcrypt_callback failed');

        Transaction.DefaultDatabase := Database;

        Database.DatabaseName := edConnectionString.Text;
        Database.Params.Clear;
        Database.Params.Add('user_name='+edUserName.Text);
        Database.Params.Add('password='+edPassword.Text);
        Database.Params.Add('sql_role_name='); 
        Database.Params.Add('lc_ctype=UTF8');    //WIN1251

        Database.DefaultTransaction := Transaction;

        Query.Database := Database;
        Query.Transaction := Transaction;

        Memo1.Lines.Add('Open db '+Database.DatabaseName);
        Database.Open;

        if Database.Connected then
          Memo1.Lines.Add('Connected!')
        else
        begin
          Memo1.Lines.Add('Failed!');
          exit;
        end;



        Query.SQL.Text := edSQLQuery.Text;



        Memo1.Lines.Add('Execute query: ' + Query.SQL.Text);
        Memo1.Lines.Add('');

        Query.Open;

        if Query.IsEmpty then
        begin
          Memo1.Lines.Add('No data!');
        end
        else
        begin
          Memo1.Lines.Add('Result:');
          Memo1.Lines.Add('----------------------------------------');


          sResult:='';
          for i := 0 to Query.FieldCount - 1 do begin
            sResult:=Query.Fields[i].FieldName;
            if i < Query.FieldCount - 1 then
              sResult:=sResult+', ';
          end;
          Memo1.Lines.Add(sResult);
          Memo1.Lines.Add('----------------------------------------');


          Query.First;
          iRowCount := 0;
          while not Query.Eof do begin
            Inc(iRowCount);
            sResult:=Format('%3d. ', [iRowCount]);

            for i := 0 to Query.FieldCount - 1 do
            begin
              if Query.Fields[i].IsNull then
                sResult:=sResult+'NULL'
              else
                sResult:=sResult+Query.Fields[i].AsString;

              if i < Query.FieldCount - 1 then
                sResult:=sResult+', ';
            end;
            Memo1.Lines.Add(sResult);;
            Query.Next;
          end;

          Memo1.Lines.Add('----------------------------------------');
          Memo1.Lines.Add(Format('Total: %d', [iRowCount]));
        end;


        Query.Close;

        Memo1.Lines.Add('');
      except
        on E: Exception do
        begin
          Memo1.Lines.Add('ERROR: ' + E.Message);
          Memo1.Lines.Add('');
        end;
      end;
    except
      on E: Exception do
      begin
        Memo1.Lines.Add('ERROR: ' + E.Message);
        Memo1.Lines.Add('');
      end;
    end
  finally
    if Assigned(Query) then
    begin
      Query.Close;
      FreeAndNil(Query);
    end;
    
    if Assigned(Transaction) then
    begin
      if Transaction.Active then
        Transaction.Commit;
      FreeAndNil(Transaction);
    end;

    if Assigned(Database) then
    begin
      if Database.Connected then
        Database.Close;
      FreeAndNil(Database);
    end;
  end;
end;


end.
