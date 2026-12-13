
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

  ShowMainMenu;
end;

// Spiel zurücksetzen und Hauptmenü anzeigen
procedure TForm1.ShowMainMenu;
begin
  Timer1.enabled := False;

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

  Form1.Hide;
  Form2.Show;

  timer1.enabled := false;
  timer2.enabled:=false;
end;

// Neues Spiel starten
procedure TForm1.Button1Click(Sender: TObject);
begin
  Coins := 0;

  // Erste Münze am oberen Rand der Straße platzieren
  Shape5.Top := Shape1.Top;
  PlaceInLane(Shape5, 2);
  Shape5.Visible := True;

  // Zweite Münze oberhalb der Straße platzieren
  Shape6.Top := Shape1.Top - Shape1.Height div 2;
  PlaceInLane(Shape6, 1);
  Shape6.Visible := False;

  // Ersten Stein auf einer zufälligen Spur platzieren
  Shape7.Top := Shape1.Top;
  PlaceInLane(Shape7, Random(3) + 1);
  Shape7.Visible := True;

  // Zweiten Stein mit Abstand zum ersten Stein platzieren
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

// Einen Stein zurücksetzen und den Abstand zum anderen Stein einhalten
procedure TForm1.ResetRock(ARock, AOtherRock: TShape);
begin
  ARock.Top := Shape1.Top;

  if ARock.Top > AOtherRock.Top - Shape1.Height div 2 then
    ARock.Top := AOtherRock.Top - Shape1.Height div 2;

  PlaceInLane(ARock, Random(3) + 1);

  ARock.Visible := ARock.Top >= Shape1.Top;
end;

// Einen Stein nach unten bewegen und bei Bedarf zurücksetzen
procedure TForm1.MoveRock(ARock, AOtherRock: TShape);
begin
  ARock.Top := ARock.Top + Speed;

  if ARock.Top + ARock.Height > Shape1.Top + Shape1.Height then
    ResetRock(ARock, AOtherRock);

  ARock.Visible := ARock.Top >= Shape1.Top;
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
  // Beide Steine nach unten bewegen
  MoveRock(Shape7, Shape8);
  MoveRock(Shape8, Shape7);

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

  // Erste Münze nach unten bewegen
  Shape5.Top := Shape5.Top + Speed;

  // Erste Münze einsammeln und den Münzstand erhöhen
  if HitsPlayer(Shape5) then
  begin
    Coins := Coins + 1;
    Label2.Caption := 'Münzen: ' + IntToStr(Coins);
    Shape5.Top := Shape1.Top + Shape1.Height;
  end;

  // Erste Münze auf einer zufälligen Spur zurücksetzen
  if Shape5.Top + Shape5.Height > Shape1.Top + Shape1.Height then
  begin
    Shape5.Top := Shape1.Top;
    PlaceInLane(Shape5, Random(3) + 1);
  end;

  // Zweite Münze nach unten bewegen
  Shape6.Top := Shape6.Top + Speed;
  Shape6.Visible := Shape6.Top >= Shape1.Top;

  // Zweite Münze einsammeln und den Münzstand erhöhen
  if HitsPlayer(Shape6) then
  begin
    Coins := Coins + 1;
    Label2.Caption := 'Münzen: ' + IntToStr(Coins);
    Shape6.Top := Shape1.Top + Shape1.Height;
  end;

  // Zweite Münze auf einer zufälligen Spur zurücksetzen
  if Shape6.Top + Shape6.Height > Shape1.Top + Shape1.Height then
  begin
    Shape6.Top := Shape1.Top;
    PlaceInLane(Shape6, Random(3) + 1);
  end;
end;

end.

