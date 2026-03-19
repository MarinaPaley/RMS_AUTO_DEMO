program Test;

uses
  Forms,
  Main in 'Main.pas' {Form1},
  FileService in 'FileService.pas',
  ProductTableLoader in 'ProductTableLoader.pas',
  ProductType in 'ProductType.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
