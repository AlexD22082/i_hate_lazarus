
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
    Shape9: TShape;
    Timer1: TTimer;
    Timer2: TTimer;
    procedure Button1Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Timer1Timer(Sender: TObject);
  private
    Spur: Integer;
    Coins: Integer;
    Speed: Integer;
    procedure ResetRound;
    procedure ShowMainMenu;
    procedure PlaceInLane(AShape: TShape; ALane: Integer);
    procedure ResetRock(ARock, AOtherRock: TShape);
    procedure SpawnObject(AShape: TShape; ATop, ALane: Integer);
    procedure UpdateCoin(ACoin: TShape);
    function HitsPlayer(AShape: TShape): Boolean;
    procedure ShowGameOver(ARock, AOtherRock: TShape);

  public

  end;

var
  Form1: TForm1;

implementation

uses Unit2;

{$R *.lfm}

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  Randomize;
  KeyPreview := True;

  Timer1.Interval := 20;
  Timer2.Interval := 5000;

  Timer1.Enabled := False;
  Timer2.Enabled := False;

  Speed := 3;
  Label1.Caption := 'Geschwindigkeit: 3';

  ResetRound;
end;

procedure TForm1.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caHide;
  ShowMainMenu;
end;

procedure TForm1.ResetRound;
begin
  Timer1.Enabled := False;
  Timer2.Enabled := False;

  Spur := 2;
  PlaceInLane(Shape4, Spur);

  Coins := 0;

  Shape5.Visible := False;
  Shape6.Visible := False;
  Shape7.Visible := False;
  Shape8.Visible := False;

  Label2.Caption:= 'Münzen: 0';
  Label3.Caption :='INFORMATIK RUNNER';

  Button1.Visible := True;
end;

procedure TForm1.ShowMainMenu;
begin
  ResetRound;
  Form2.Show;
  Hide;
end;

// Neues Spiel starten
procedure TForm1.Button1Click(Sender: TObject);
begin
  Coins := 0;

  // Noch nicht platzierte Objekte liegen ausserhalb des Spawn-Bereichs.
  Shape5.Top := Shape1.Top + Shape1.Height;
  Shape6.Top := Shape5.Top;
  Shape7.Top := Shape5.Top;
  Shape8.Top := Shape5.Top;

  SpawnObject(Shape5, Shape1.Top, 2);
  SpawnObject(Shape6, Shape1.Top - Shape1.Height div 2, 1);
  SpawnObject(Shape7, Shape1.Top, Random(3) + 1);
  ResetRock(Shape8, Shape7);

  Button1.Visible := False;
  Timer1.Enabled := True;
  SetFocus;
end;

// Steuerung des Spielers mit den Pfeiltasten oder A und D
procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if not Timer1.Enabled then
    Exit;

  if (Key = 39) or (Key = 68) then
    Spur := Spur + 1;

  if (Key = 37) or (Key = 65) then
    Spur := Spur - 1;

  // Der Spieler darf die drei Spuren nicht verlassen
  if Spur > 3 then
    Spur := 3;

  if Spur < 1 then
    Spur := 1;

  PlaceInLane(Shape4, Spur);
end;

// Ein Objekt mittig auf der ausgewählten Spur platzieren
procedure TForm1.PlaceInLane(AShape: TShape; ALane: Integer);
begin
  case ALane of
    1: AShape.Left := 288;
    2: AShape.Left := 400;
    3: AShape.Left := 512;
  end;
end;

// Neue Objekte mit Abstand zu allen Objekten auf derselben Spur platzieren.
procedure TForm1.SpawnObject(AShape: TShape; ATop, ALane: Integer);
var
  Obstacles: array[0..3] of TShape;
  Other: TShape;
  Gap, SpawnTop: Integer;
begin
  Obstacles[0] := Shape5;
  Obstacles[1] := Shape6;
  Obstacles[2] := Shape7;
  Obstacles[3] := Shape8;
  Gap := Shape1.Width div 8;
  PlaceInLane(AShape, ALane);
  repeat
    SpawnTop := ATop;
    for Other in Obstacles do
      if (Other <> AShape) and
        (AShape.Left < Other.Left + Other.Width) and
        (AShape.Left + AShape.Width > Other.Left) and
        (ATop < Other.Top + Other.Height + Gap) and
        (ATop + AShape.Height + Gap > Other.Top) then
        ATop := Other.Top - AShape.Height - Gap;
  until ATop = SpawnTop;

  AShape.Top := ATop;
  AShape.Visible := ATop >= Shape1.Top;
end;

procedure TForm1.ResetRock(ARock, AOtherRock: TShape);
var
  SpawnTop: Integer;
begin
  SpawnTop := AOtherRock.Top - Shape1.Height div 2;
  if SpawnTop > Shape1.Top then
    SpawnTop := Shape1.Top;
  SpawnObject(ARock, SpawnTop, Random(3) + 1);
end;

procedure TForm1.UpdateCoin(ACoin: TShape);
begin
  if HitsPlayer(ACoin) then
  begin
    Inc(Coins);
    Label2.Caption := 'Münzen: ' + IntToStr(Coins);
    SpawnObject(ACoin, Shape1.Top, Random(3) + 1);
  end
  else if ACoin.Top + ACoin.Height > Shape1.Top + Shape1.Height then
    SpawnObject(ACoin, Shape1.Top, Random(3) + 1);
end;

// Prüfen, ob ein sichtbares Objekt den Spieler berührt
function TForm1.HitsPlayer(AShape: TShape): Boolean;
var
  Overlap: TRect;
begin
  Overlap := Rect(0, 0, 0, 0);

  Result := AShape.Visible and
    IntersectRect(Overlap, AShape.BoundsRect, Shape4.BoundsRect);
end;

// Spiel anhalten und die Auswahl zum Weiterspielen anzeigen
procedure TForm1.ShowGameOver(ARock, AOtherRock: TShape);
const
  ScoreText: String = 'Du hast verloren. Gesammelte Münzen: %d';
  ContinueText: String = 'Weiterspielen';
  MenuText: String = 'Zum Hauptmenü';
begin
  Timer1.Enabled := False;

  if QuestionDlg('Spiel vorbei', Format(ScoreText, [Coins]),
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

// Bewegung der Steine und Münzen sowie Kollisionsprüfung
procedure TForm1.Timer1Timer(Sender: TObject);
begin
  Shape5.Top := Shape5.Top + Speed;
  Shape6.Top := Shape6.Top + Speed;
  Shape7.Top := Shape7.Top + Speed;
  Shape8.Top := Shape8.Top + Speed;

  if Shape7.Top + Shape7.Height > Shape1.Top + Shape1.Height then
    ResetRock(Shape7, Shape8);
  if Shape8.Top + Shape8.Height > Shape1.Top + Shape1.Height then
    ResetRock(Shape8, Shape7);
  Shape7.Visible := Shape7.Top >= Shape1.Top;
  Shape8.Visible := Shape8.Top >= Shape1.Top;
  Shape5.Visible := Shape5.Top >= Shape1.Top;
  Shape6.Visible := Shape6.Top >= Shape1.Top;

  // Kollision mit dem ersten Stein prüfen
  if HitsPlayer(Shape7) then
  begin
    ShowGameOver(Shape7, Shape8);
    Exit;
  end;

  // Kollision mit dem zweiten Stein prüfen
  if HitsPlayer(Shape8) then
  begin
    ShowGameOver(Shape8, Shape7);
    Exit;
  end;

  UpdateCoin(Shape5);
  UpdateCoin(Shape6);
end;

end.

