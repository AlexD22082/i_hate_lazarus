unit Unit1;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Types, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls;

type

  { TForm1 }

  TForm1 = class(TForm)
    Button1: TButton;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Shape1: TShape;
    Shape2: TShape;
    Shape3: TShape;
    Shape4: TShape;
    Shape5: TShape;
    Shape6: TShape;
    Shape7: TShape;
    Shape8: TShape;
    Timer1: TTimer;
    Timer2: TTimer;
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Timer1Timer(Sender: TObject);
  private
    Spur: Integer;
    Coins: Integer;
    Speed: Integer;
    procedure ShowMainMenu;
    procedure PlaceInLane(AShape: TShape; ALane: Integer);
    procedure ResetRock(ARock, AOtherRock: TShape);
    procedure MoveRock(ARock, AOtherRock: TShape);
    function HitsPlayer(AShape: TShape): Boolean;
    procedure ShowGameOver(ARock, AOtherRock: TShape);


  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  Randomize;
  // Initialisiert den Zufallszahlengenerator.

  KeyPreview := True;
  // Das Formular verarbeitet Tastatureingaben zuerst.

  // Die Ereignisse sind im Objektinspektor zugeordnet.

  Timer1.Interval := 20;
  Timer2.Interval := 5000;

  Timer1.Enabled := False;
  Timer2.Enabled := False;

  Speed := 3;
  Label1.Caption := 'Speed: 3';
  ShowMainMenu;
end;

procedure TForm1.ShowMainMenu;
begin
  Timer1.Enabled := False;
  Spur := 2;
  PlaceInLane(Shape4, Spur);
  Coins := 0;
  Shape5.Visible := False;
  Shape6.Visible := False;
  Shape7.Visible := False;
  Shape8.Visible := False;
  Label2.Caption := 'Coins: 0';
  Label3.Caption := '';
  Button1.Visible := True;
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  Coins := 0;

  // перша монета — на верх дороги
  Shape5.Top := Shape1.Top;
  PlaceInLane(Shape5, 2);
  Shape5.Visible := True;

  // друга монета — над вікном, щоб падала пізніше
  Shape6.Top := Shape1.Top - Shape1.Height div 2;
  PlaceInLane(Shape6, 1);
  Shape6.Visible := False;

  Shape7.Top := Shape1.Top;
  PlaceInLane(Shape7, Random(3) + 1);
  Shape7.Visible := True;
  ResetRock(Shape8, Shape7);

  Button1.Visible := False;
  Timer1.Enabled := True;
  SetFocus;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if not Timer1.Enabled then
    Exit;

  Label3.Caption := IntToStr(Key);
  if (Key = 39) or (Key = 68) then
    Spur := Spur + 1;

  if (Key = 37) or (Key = 65)  then
    Spur := Spur - 1;


  if Spur > 3 then
    Spur := 3;
  if Spur < 1 then
    Spur := 1;

  PlaceInLane(Shape4, Spur);
end;

procedure TForm1.PlaceInLane(AShape: TShape; ALane: Integer);
var
  Lane: TShape;
begin
  case ALane of
    1: Lane := Shape1;
    2: Lane := Shape2;
  else
    Lane := Shape3;
  end;
  AShape.Left := Lane.Left + (Lane.Width - AShape.Width) div 2;
end;

procedure TForm1.ResetRock(ARock, AOtherRock: TShape);
begin
  ARock.Top := Shape1.Top;
  if ARock.Top > AOtherRock.Top - Shape1.Height div 2 then
    ARock.Top := AOtherRock.Top - Shape1.Height div 2;
  PlaceInLane(ARock, Random(3) + 1);
  ARock.Visible := ARock.Top >= Shape1.Top;
end;

procedure TForm1.MoveRock(ARock, AOtherRock: TShape);
begin
  ARock.Top := ARock.Top + Speed;
  if ARock.Top + ARock.Height > Shape1.Top + Shape1.Height then
    ResetRock(ARock, AOtherRock);
  ARock.Visible := ARock.Top >= Shape1.Top;
end;

function TForm1.HitsPlayer(AShape: TShape): Boolean;
var
  Overlap: TRect;
begin
  Overlap := Rect(0, 0, 0, 0);
  Result := AShape.Visible and
    IntersectRect(Overlap, AShape.BoundsRect, Shape4.BoundsRect);
end;

procedure TForm1.ShowGameOver(ARock, AOtherRock: TShape);
const
  ScoreText: UTF8String = 'Зіткнення з каменем. Зібрано монет: %d';
  ContinueText: UTF8String = 'Продовжити';
  MenuText: UTF8String = 'Головне меню';
begin
  Timer1.Enabled := False;
  if QuestionDlg('Game Over', Format(ScoreText, [Coins]),
    mtWarning, [mrRetry, ContinueText, 'IsDefault',
      mrCancel, MenuText, 'IsCancel'], 0) = mrRetry then
  begin
    ResetRock(ARock, AOtherRock);
    SetFocus;
    Timer1.Enabled := True;
  end
  else
    ShowMainMenu;
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
  MoveRock(Shape7, Shape8);
  MoveRock(Shape8, Shape7);
  if HitsPlayer(Shape7) then
  begin
    ShowGameOver(Shape7, Shape8);
    Exit;
  end;
  if HitsPlayer(Shape8) then
  begin
    ShowGameOver(Shape8, Shape7);
    Exit;
  end;

  Shape5.Top := Shape5.Top + Speed;
  // зловив? (моя смуга І долетіла до машинки)
  if HitsPlayer(Shape5) then
  begin
    Coins := Coins + 1;
    Label2.Caption := 'Coins: ' + IntToStr(Coins);
    Shape5.Top := Shape1.Top + Shape1.Height;
  end;

  // долетіла до низу → нагору на випадкову смугу
  if Shape5.Top + Shape5.Height > Shape1.Top + Shape1.Height then
  begin
    Shape5.Top := Shape1.Top;
    PlaceInLane(Shape5, Random(3) + 1);
  end;

  Shape6.Top := Shape6.Top + Speed;
  Shape6.Visible := Shape6.Top >= Shape1.Top;

  if HitsPlayer(Shape6) then
  begin
    Coins := Coins + 1;
    Label2.Caption := 'Coins: ' + IntToStr(Coins);
    Shape6.Top := Shape1.Top + Shape1.Height;
  end;

  if Shape6.Top + Shape6.Height > Shape1.Top + Shape1.Height then
  begin
    Shape6.Top := Shape1.Top;
    PlaceInLane(Shape6, Random(3) + 1);
  end;
end;

end.

