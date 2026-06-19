program CryptTest7;

uses
  Forms,
  ufmMain in 'ufmMain.pas' {fmMain},
  uCryptHelper in 'uCryptHelper.pas',
  ufmLoginDialog in 'ufmLoginDialog.pas' {fmLoginDialog};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfmMain, fmMain);
  Application.Run;
end.
