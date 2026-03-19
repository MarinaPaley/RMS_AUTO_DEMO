unit FileService;

interface

uses
  Classes,
  Dialogs,
  ProductType,
  SysUtils;

type
  TCsvProductParser = class
  private
    FProducts: TProductArray;
    FDelimetr: Char;
    FFilename: string;
    FFormatSettings: TFormatSettings;

    function  ParseLine(const Line: string; Index: Integer): Boolean;
    function  GetCount: Integer;
    procedure ClearData;
    
  public
    constructor Create;
    destructor  Destroy; override;
    function    LoadFromFile(const FileName: string): Boolean;
    function    SaveToFile(const FileName: string): Boolean;
    procedure   Clear;

    property Delimetr: Char read FDelimetr write FDelimetr;
    property FileName: string  read FFileName;
    property Products: TProductArray read FProducts write FProducts;
    property Count: Integer read GetCount;
end;

implementation

{ TCsvProductParser }

procedure TCsvProductParser.Clear;
begin
  ClearData;
  FFileName := '';
end;

procedure TCsvProductParser.ClearData;
begin
  Setlength(FProducts, 0);
end;

constructor TCsvProductParser.Create;
begin
  inherited Create;

  FDelimetr := ';';

  // @NOTE: Для Delphi 7 не нужен вызов Create
  // FFormatSettings := TFormatSettings.Create;
  FFormatSettings.DecimalSeparator := ',';

  ClearData;
end;

destructor TCsvProductParser.Destroy;
begin
  Clear;
  inherited Destroy;
end;

function TCsvProductParser.GetCount: Integer;
begin
  Result := Length(FProducts);
end;

function TCsvProductParser.LoadFromFile(const FileName: string): Boolean;
const
  ExpandFactor = 2;
var
  FileStream: TextFile;
  Line: string;
  LineCount, Capacity: Integer;
begin
  Result := False;
  Clear;
  
  if not FileExists(FileName) then Exit;
  
  Capacity := 100;
  LineCount := 0;
  SetLength(FProducts, Capacity);
  
  AssignFile(FileStream, FileName);

  try
    Reset(FileStream);
    // Пропуск заголовка
    if not Eof(FileStream) then
      ReadLn(FileStream, Line);
    
    while not Eof(FileStream) do
      begin
        ReadLn(FileStream, Line);
      
        if Trim(Line) = '' then
         Continue;

        if LineCount >= Capacity then
        begin
          Capacity := Capacity * ExpandFactor;
          SetLength(FProducts, Capacity);
        end;
      
        if ParseLine(Line, LineCount) then
          Inc(LineCount);
      end;

    SetLength(FProducts, LineCount);
    FFileName := FileName;
    Result := True;
  finally
    CloseFile(FileStream);
  end;
end;

function TCsvProductParser.ParseLine(const Line: string; Index: Integer ): Boolean;
const
    PartsNumber = 4;
var
    Parts: TStringList;
    sPrice, sQty: string;
    i, Start: Integer;
begin
    Result := False;
    Parts := TStringList.Create;
    try
      Start := 1;
      for i := 1 to Length(Line) do
        begin
          if Line[i] = FDelimetr then
            begin
              Parts.Add(Copy(Line, Start, i - Start));
              Start := i + 1;
            end;
        end;
      Parts.Add(Copy(Line, Start, Length(Line) - Start + 1));

      // @NOTE: Можно сделать более мягкое условие Parts.Count < PartsNumber
      if Parts.Count <> PartsNumber then
        Exit;

      with FProducts[index] do
        begin
          Brand := Trim(Parts[0]);
          Article := Trim(Parts[1]);
          sPrice := Trim(Parts[2]);
          if not TryStrToFloat(sPrice, Price, FFormatSettings) then
            begin
              ShowMessage(Parts[2]);
              Exit;
            end;

          sQty := Trim(Parts[3]);
          if not TryStrToInt(sQty, Quantity) then
            begin
              ShowMessage(Parts[3]);
              Exit;
            end;
        end;

      Result := True;
    finally
      Parts.Free;
    end;
end;

function TCsvProductParser.SaveToFile(const filename: string): Boolean;
var
    f: TextFile;
    i: Integer;
    sLine: string;
begin
  Result := False;

  try
    AssignFile(F, filename);
    Rewrite(F);

    //Заголовок
    Writeln(F, 'Brand;Number;Price;Qty');

    try
      for i := 0 to High(FProducts) do
      with FProducts[i] do
        begin
          sLine := Format(
            '%s%s%s%s%.2f%s%d',
            [Brand, FDelimetr, Article, FDelimetr, Price, FDelimetr, Quantity]);

          WriteLn(F, sLine);
        end;

      Result := True;
    finally
      CloseFile(F);
    end;
  except
    on E: Exception do
      ShowMessage('Ошибка записи: ' + E.Message);
  end;
end;

end.
