unit Main;

interface

uses
  ADODB,
  Classes,
  ComObj,
  Controls,
  DB,
  Dialogs,
  FileService,
  Forms,
  Graphics,
  Messages,
  ProductTableLoader,
  ProductType,
  StdCtrls,
  SysUtils,
  Variants,
  Windows, ComCtrls;

type
  TForm1 = class(TForm)
    btnLoad: TButton;
    dlgOpen1: TOpenDialog;
    btnSaveFile: TButton;
    dlgSave1: TSaveDialog;
    btnDeleteDuplicates: TButton;
    procedure btnLoadClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnSaveFileClick(Sender: TObject);
    procedure btnDeleteDuplicatesClick(Sender: TObject);
  private
    FADOConnection: TADOConnection;

    function GetConnectionString: string;
    procedure ConnectToDatabase;
    procedure DisconnectFromDatabase;
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.btnLoadClick(Sender: TObject);
var
  Parser: TCsvProductParser;
  Loader: TProductLoader;
begin
  dlgOpen1.Filter := 'CSV Files|*.csv';
  if dlgOpen1.Execute then
  begin
    Parser := TCsvProductParser.Create;
    Loader := nil;
    try
      Parser.Delimetr := ';';

      Cursor := crHourGlass;
      btnLoad.Enabled := False;

      if Parser.LoadFromFile(dlgOpen1.FileName) then
        begin
          Application.ProcessMessages;
          ConnectToDatabase;
          Loader := TProductLoader.Create(FADOConnection);
          Loader.LoadData(Parser.Products);
          btnSaveFile.Enabled := True;
          btnDeleteDuplicates.Enabled := True;
          Cursor := crDefault;
          ShowMessage('Загрузка завершена');
        end
      else
        begin
          ShowMessage('Не удалось загрузить файл');
        end;
    finally
      btnLoad.Enabled := True;
      Parser.Free;
      Loader.Free;
      Cursor := crDefault;
      DisconnectFromDatabase;
    end;
  end;
end;

procedure TForm1.ConnectToDatabase;
begin
  if not FADOConnection.Connected then
    begin
      FADOConnection.ConnectionString := GetConnectionString;
      FADOConnection.LoginPrompt := False;
      FADOConnection.Connected := True;
    end;
end;

procedure TForm1.DisConnectFromDatabase;
begin
  if FADOConnection.Connected then
    FADOConnection.Connected := False;
end;

function TForm1.GetConnectionString: string;
begin
  // @TODO: Стоит вынести в конфиги.
  Result := 'Provider=SQLOLEDB.1;'
    + 'Initial Catalog=tempdb;'
    + 'Integrated Security=SSPI;'
    + 'Persist Security Info=False';
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  FADOConnection := TADOConnection.Create(nil);
  btnSaveFile.Enabled := False;
  btnDeleteDuplicates.Enabled := False;
end;

procedure TForm1.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  FADOConnection.Free;
end;

procedure TForm1.btnSaveFileClick(Sender: TObject);
var
  Parser: TCsvProductParser;
  Products: TProductArray;
  Saver: TProductLoader;
begin
  ConnectToDatabase;
  Saver := TProductLoader.Create(FADOConnection);
  Products := Saver.SelectData;

  if Length(Products) = 0 then
    begin
      ShowMessage('Таблица пуста');
      Exit;
    end;

  dlgSave1.Filter := 'CSV Files|*.csw';
  dlgSave1.DefaultExt := 'csw';

  if not dlgSave1.Execute then
    Exit;

  Parser := TCsvProductParser.Create;
  try
    Parser.Products := Products;

    if Parser.SaveToFile(dlgSave1.FileName) then
      ShowMessage('Запись в файл завершена');
  finally
    Parser.Free;
  end;
end;

procedure TForm1.btnDeleteDuplicatesClick(Sender: TObject);
var
  Deleter: TProductLoader;
begin
  ConnectToDatabase;
  Deleter := TProductLoader.Create(FADOConnection);
  if Deleter.DeleteDublicates then
    ShowMessage('Дубликаты удалены')
  else
    ShowMessage('Непредвиденная ошибка при удалении дубликатов');
end;

end.
