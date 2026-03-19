unit ProductType;

interface

type
  TProduct = record
    Brand:    string;
    Article:  string;
    Price:    Double;
    Quantity: Integer;
end;

TProductArray = array of TProduct;

implementation

end.
 