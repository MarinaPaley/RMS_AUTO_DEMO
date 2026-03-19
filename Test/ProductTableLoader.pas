unit ProductTableLoader;

interface

uses
  ADODB,
  Classes,
  FileService,
  ProductType,
  SysUtils;

type
  TProductLoader = class
  private
    FConnectionError: string;
    FConnectedError: string;
    FConnection: TADOConnection;
    FQuery: TADOQuery;
    FTableName: string;
    FRecordsAffected: Integer;

    procedure CheckConnection;

  public
    constructor Create(AConnection: TADOConnection);
    destructor Destroy; override;

    procedure CreateTableIfNotExists;
    procedure LoadData(const Products: TProductArray);
    function  SelectData: TProductArray;
    function  DeleteDublicates: Boolean;

    property TableName: string read FTableName;
    property RecordsAffected: Integer read FRecordsAffected;
end;

implementation

{ TProductLoader }

procedure TProductLoader.CheckConnection;
begin
  if not Assigned(FConnection) then
    raise Exception.Create(FConnectionError);

  if not FConnection.Connected then
    raise Exception.Create(FConnectedError);
end;

constructor TProductLoader.Create(AConnection: TADOConnection);
begin
  inherited Create;

  FConnectionError := 'Отсутсвует подключение к БД';
  FConnectedError := 'Подключение не активно';

  if not Assigned(AConnection) then
    raise Exception.Create(FConnectionError);

  FConnection := AConnection;
  FTableName := 'dbo.Products';
  FRecordsAffected := 0;

  FQuery := TADOQuery.Create(nil);
  FQuery.Connection := FConnection;
end;

procedure TProductLoader.CreateTableIfNotExists;
var
  sSQL: string;
begin
  CheckConnection;

  sSQL := 'IF OBJECT_ID(''' + FTableName + ''', ''U'') IS NULL '
      + 'BEGIN '
      + ' CREATE TABLE ' + FTableName + '('
      + '   ID INT IDENTITY(1, 1) PRIMARY KEY, '
      + '   BRAND NVARCHAR(25), '
      + '   ARTICLE NVARCHAR(25), '
      + '   PRICE DECIMAL(18,2), '
      + '   QUANTITY INT '
      + ' ); '
      + 'END';

  FQuery.SQL.Text := sSQL;
  FQuery.ExecSQL;
end;

function TProductLoader.DeleteDublicates: Boolean;
var
  sSQL: string;
begin
  try
    CheckConnection;

    sSQL := 'WITH Dublicates AS ('
            + ' SELECT ID, Brand, Article, Price, Quantity, ROW_NUMBER() OVER ('
            + ' PARTITION BY Brand, Article'
            + ' ORDER BY Price DESC, Quantity ASC) AS RowNumber'
            + ' FROM dbo.Products)'
            + ' DELETE FROM Dublicates WHERE RowNumber > 1;';

    FQuery.SQL.Text := sSQL;
    FQuery.ExecSQL;

    Result := True;

  except
    Result := False;
  end;
end;

destructor TProductLoader.Destroy;
begin
  FQuery.Free;

  inherited;
end;

procedure TProductLoader.LoadData(const Products: TProductArray);
var
  i: Integer;
  sSQL: string;
begin
  CheckConnection;
  CreateTableIfNotExists;

  if Length(Products) = 0 then
    Exit;

  FConnection.BeginTrans;
  try
      sSQL := 'INSERT INTO ' + FTableName
        + ' (Brand, Article, Price, Quantity)'
        + ' VALUES (:Brand, :Article, :Price, :Quantity)';

      FQuery.SQL.Text := sSQL;
      FRecordsAffected := 0;

      for i := 0 to High(Products) do
        begin
          with Products[i] do
            begin
              FQuery.Parameters.ParamByName('Brand').Value := Brand;
              FQuery.Parameters.ParamByName('Article').Value := Article;
              FQuery.Parameters.ParamByName('Price').Value := Price;
              FQuery.Parameters.ParamByName('Quantity').Value := Quantity;
            end;

            FQuery.ExecSQL;
            Inc(FRecordsAffected);
        end;

        FConnection.CommitTrans;
  except
    on E: Exception do
      begin
        FConnection.RollbackTrans;

        raise Exception.CreateFmt(
          'Ошибка загрузки данных (%d из %d): %s',
          [FRecordsAffected, Length(Products), E.Message]);
      end;
  end;
end;

function TProductLoader.SelectData: TProductArray;
var
  Count : Integer;
begin
  CheckConnection;

  FQuery.SQL.Text := 'SELECT Brand, Article, Price, Quantity FROM dbo.Products;';
  FQuery.Open;

  Count := 0;
  SetLength(Result, FQuery.RecordCount);

  while not FQuery.Eof do
    begin
      Result[Count].Brand := FQuery.FieldByName('Brand').AsString;
      Result[Count].Article := FQuery.FieldByNAme('Article').AsString;
      Result[Count].Price := FQuery.FieldByName('Price').AsFloat;
      Result[Count].Quantity := FQuery.FieldByName('Quantity').AsInteger;
      Inc(Count);
      FQuery.Next;
    end;
end;

end.
