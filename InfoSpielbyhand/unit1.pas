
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
    Button2: TButton;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    LbTest: TLabel;   // TEST: zeigt alle Werte rechts im Fenster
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
    procedure Button2Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Timer1Timer(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
  private
    Spur: Integer;
    Coins: Integer;
    Speed: Integer;
    TestLog: TStringList;   // TEST: die letzten Schritte, der neueste oben
    procedure ResetRound;
    procedure ShowMainMenu;
    procedure PlaceInLane(AShape: TShape; ALane: Integer);
    procedure ResetRock(ARock, AOtherRock: TShape);
    procedure SpawnObject(AShape: TShape; ATop, ALane: Integer);
    procedure UpdateCoin(ACoin: TShape);
    function HitsPlayer(AShape: TShape): Boolean;
    function PassContinueQuiz: Boolean;
    procedure ShowGameOver(ARock, AOtherRock: TShape);

    // TEST: alles für die Test-Anzeige
    procedure TestStep(AText: string);
    procedure ShowTest;
    function ShapeName(AShape: TShape): string;
    function ShapeInfo(AShape: TShape): string;

  public
    TestMode: Boolean;   // TEST: an/aus, wird in den Einstellungen umgeschaltet
  end;

var
  Form1: TForm1;

implementation

uses Unit2, Unit3;

{$R *.lfm}

{ "Buch S. ..." = Seite im Lehrbuch
  Damann/Wemßen: Objektorientierte Programmierung mit Delphi, Band 1 (Klett) }

type
  TQuestion = record
    Prompt, Hint: string;
    Answers: array[0..2] of string;
    Correct: 0..2;
  end;

const
  Questions: array[0..29] of TQuestion = (
    { Caesar -3 }
    (Prompt: 'KHOOR';  Hint: 'CAESAR -3'; Answers: ('HELLO',  'KELLO',  'IFMMP');  Correct: 0),
    (Prompt: 'ZRUOG';  Hint: 'CAESAR -3'; Answers: ('ZORLD',  'WORLD',  'VORLD');  Correct: 1),
    (Prompt: 'FRGH';   Hint: 'CAESAR -3'; Answers: ('CORE',   'MODE',   'CODE');   Correct: 2),
    (Prompt: 'GDWD';   Hint: 'CAESAR -3'; Answers: ('DATA',   'DATE',   'DADA');   Correct: 0),
    (Prompt: 'VHFUHW'; Hint: 'CAESAR -3'; Answers: ('SYSTEM', 'SECRET', 'SERVER'); Correct: 1),
    (Prompt: 'DWWDFN'; Hint: 'CAESAR -3'; Answers: ('ACCESS', 'DEFEND', 'ATTACK'); Correct: 2),
    { XOR }
    (Prompt: '0101 XOR 0011'; Hint: 'BITWISE XOR'; Answers: ('0110', '0100', '0010'); Correct: 0),
    (Prompt: '1010 XOR 1111'; Hint: 'BITWISE XOR'; Answers: ('1111', '0101', '1010'); Correct: 1),
    (Prompt: '1100 XOR 1010'; Hint: 'BITWISE XOR'; Answers: ('1110', '0010', '0110'); Correct: 2),
    (Prompt: '1111 XOR 0101'; Hint: 'BITWISE XOR'; Answers: ('1010', '1110', '0101'); Correct: 0),
    (Prompt: '1001 XOR 0011'; Hint: 'BITWISE XOR'; Answers: ('1100', '1010', '1001'); Correct: 1),
    (Prompt: '0110 XOR 1100'; Hint: 'BITWISE XOR'; Answers: ('1110', '0110', '1010'); Correct: 2),
    { Hex -> decimal }
    (Prompt: 'HEX 2A'; Hint: 'TO DECIMAL'; Answers: ('32',  '42',  '52');  Correct: 1),
    (Prompt: 'HEX 1F'; Hint: 'TO DECIMAL'; Answers: ('21',  '15',  '31');  Correct: 2),
    (Prompt: 'HEX 10'; Hint: 'TO DECIMAL'; Answers: ('16',  '10',  '20');  Correct: 0),
    (Prompt: 'HEX FF'; Hint: 'TO DECIMAL'; Answers: ('256', '255', '225'); Correct: 1),
    (Prompt: 'HEX 3C'; Hint: 'TO DECIMAL'; Answers: ('48',  '64',  '60');  Correct: 2),
    (Prompt: 'HEX 64'; Hint: 'TO DECIMAL'; Answers: ('100', '64',  '96');  Correct: 0),
    { Binary -> ASCII }
    (Prompt: '01001000'; Hint: 'ASCII'; Answers: ('H', 'A', 'X'); Correct: 0),
    (Prompt: '01000001'; Hint: 'ASCII'; Answers: ('B', 'A', 'C'); Correct: 1),
    (Prompt: '01000010'; Hint: 'ASCII'; Answers: ('A', 'C', 'B'); Correct: 2),
    (Prompt: '01011010'; Hint: 'ASCII'; Answers: ('Z', 'X', 'Y'); Correct: 0),
    (Prompt: '00110001'; Hint: 'ASCII'; Answers: ('0', '1', '2'); Correct: 1),
    (Prompt: '00110000'; Hint: 'ASCII'; Answers: ('1', '2', '0'); Correct: 2),
    { Binary -> decimal }
    (Prompt: 'BINARY 1010';   Hint: 'TO DECIMAL'; Answers: ('10', '8',  '12'); Correct: 0),
    (Prompt: 'BINARY 1111';   Hint: 'TO DECIMAL'; Answers: ('14', '15', '16'); Correct: 1),
    (Prompt: 'BINARY 10000';  Hint: 'TO DECIMAL'; Answers: ('8',  '10', '16'); Correct: 2),
    (Prompt: 'BINARY 11001';  Hint: 'TO DECIMAL'; Answers: ('25', '24', '26'); Correct: 0),
    (Prompt: 'BINARY 100000'; Hint: 'TO DECIMAL'; Answers: ('16', '32', '64'); Correct: 1),
    (Prompt: 'BINARY 111111'; Hint: 'TO DECIMAL'; Answers: ('31', '64', '63'); Correct: 2)
  );

{ ===========================================================================
  TEST-ANZEIGE
  TestMode = True  -> rechts im Spiel sieht man alle Werte und die letzten Schritte
  TestMode = False -> Test-Anzeige ist aus
  Umschalten: im Hauptmenü unter Einstellungen.
  Alle Test-Zeilen im Code sind mit "// TEST" markiert.
  =========================================================================== }

// TEST: welcher Name gehört zu welchem Shape?
function TForm1.ShapeName(AShape: TShape): string;
begin
  if AShape = Shape5 then Result := 'Монетка 1'
  else if AShape = Shape6 then Result := 'Монетка 2'
  else if AShape = Shape7 then Result := 'Камінь 1'
  else if AShape = Shape8 then Result := 'Камінь 2'
  else Result := 'Гравець';
end;

// TEST: eine Zeile mit Top, Spur und sichtbar/versteckt
function TForm1.ShapeInfo(AShape: TShape): string;
var
  Lane: Integer;
begin
  case AShape.Left of
    288: Lane := 1;
    400: Lane := 2;
    512: Lane := 3;
  else
    Lane := 0;
  end;
  Result := ShapeName(AShape) + ': Top ' + IntToStr(AShape.Top) +
    ' смуга ' + IntToStr(Lane) + ' ' + BoolToStr(AShape.Visible, 'видно', 'сховано');
end;

// TEST: alle Werte in LbTest schreiben
procedure TForm1.ShowTest;
var
  Total: Integer;
begin
  if not TestMode then Exit;

  Total := 0;
  // Buch S. 199: Test auf Nil = gibt es das Objekt schon?
  if Form3 <> nil then        // Form3 gibt es erst etwas später als Form1
    Total := Form3.Coins;     // просто не дає програмі впасти

  LbTest.Caption :=
    '===== ТЕСТ =====' + LineEnding +
    'Timer1: ' + BoolToStr(Timer1.Enabled, 'УВІМК', 'ВИМК') +
    '   Speed: ' + IntToStr(Speed) + LineEnding +
    'Гравець: смуга ' + IntToStr(Spur) + ' Left ' + IntToStr(Shape4.Left) + LineEnding +
    ShapeInfo(Shape5) + LineEnding +
    ShapeInfo(Shape6) + LineEnding +
    ShapeInfo(Shape7) + LineEnding +
    ShapeInfo(Shape8) + LineEnding +
    'Монетки: ' + IntToStr(Coins) + '   Всього: ' + IntToStr(Total) + LineEnding +
    LineEnding +
    '--- Останні кроки ---' + LineEnding +
    TestLog.Text;
end;

// TEST: einen Schritt oben in die Liste schreiben (max. 10 Schritte)
procedure TForm1.TestStep(AText: string);
begin
  if not TestMode then Exit;

    TestLog.Insert(0, AText);            // neuer Schritt ganz oben
  while TestLog.Count > 10 do
    TestLog.Delete(TestLog.Count - 1); // ältesten Schritt löschen
  ShowTest;
end;

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin
  TestLog := TStringList.Create;        // TEST
  TestMode := True;                     // TEST: am Anfang an
  LbTest.Visible := TestMode;           // TEST

  Randomize;               // Buch S. 141: Zufallszahlen vorbereiten
  KeyPreview := True;

  // Buch S. 45-46: Timer, Interval in Millisekunden, Enabled = an/aus
  Timer1.Interval := 20;
  Timer2.Interval := 5000;

  Timer1.Enabled := False;
  Timer2.Enabled := False;

  Speed := 3;
  Label1.Caption := 'Geschwindigkeit: 3';

  TestStep('FormCreate: таймер вимк, Speed 3');  // TEST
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

  // Geschwindigkeit wieder auf Anfang
  Speed := 3;
  Label1.Caption := 'Geschwindigkeit: 3';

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

  TestStep('ResetRound: смуга 2, монетки 0');  // TEST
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
  TestStep('Натиснули START');  // TEST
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

  // Farbe des Autos aus dem Shop nehmen
  // Brush.Color: https://lazarus-ccr.sourceforge.io/docs/lcl/graphics/tbrush.color.html
  Shape4.Brush.Color := Skins[Form3.SelectedSkin].Color;

  Button1.Visible := False;
  Timer1.Enabled := True;
  Timer2.Enabled := True;   // alle 5 Sekunden schneller
  SetFocus;
  TestStep('Таймер увімк -> гра йде');  // TEST
end;

// Alle 5 Sekunden: Geschwindigkeit +1 (höchstens 10)
// Buch S. 45-46: Timer, S. 140: Inc
procedure TForm1.Timer2Timer(Sender: TObject);
begin
  // Nur wenn das Spiel läuft (nicht bei Pause, Hilfe oder Quiz)
  if Timer1.Enabled and (Speed < 25) then
  begin
    Inc(Speed);
    Label1.Caption := 'Geschwindigkeit: ' + IntToStr(Speed);
    TestStep('Швидше! Speed = ' + IntToStr(Speed));  // TEST
  end;
end;

// Hilfe-Knopf: kurze Anleitung anzeigen, das Spiel macht solange Pause
procedure TForm1.Button2Click(Sender: TObject);
var
  WasRunning: Boolean;
begin
  WasRunning := Timer1.Enabled; // lief das Spiel gerade?
  Timer1.Enabled := False;      // Pause
  TestStep('Hilfe: WasRunning = ' + BoolToStr(WasRunning, True) + ', пауза');  // TEST

  ShowMessage('SO WIRD GESPIELT' + LineEnding + LineEnding +
    'Pfeiltasten oder A / D: Spur wechseln' + LineEnding +
    'Gelbe Münzen einsammeln' + LineEnding +
    'Grauen Steinen ausweichen' + LineEnding + LineEnding +
    'Verloren? Beantworte 3 Fragen richtig,' + LineEnding +
    'dann darfst du weiterspielen.' + LineEnding + LineEnding +
    'Mit den Münzen kaufst du im Shop (Hauptmenü) neue Autos.');

  Timer1.Enabled := WasRunning; // weiterspielen, falls es vorher lief
  TestStep('Hilfe закрито: таймер ' + BoolToStr(Timer1.Enabled, 'увімк', 'вимк'));  // TEST
  SetFocus;                     // damit die Pfeiltasten wieder gehen
  // Buch S. 14: Fokus (ActiveControl), SetFocus selbst steht nicht im Buch
  // SetFocus: https://lazarus-ccr.sourceforge.io/docs/lcl/controls/twincontrol.setfocus.html
end;

// Steuerung des Spielers mit den Pfeiltasten oder A und D
// Buch S. 168: OnKeyDown, in Key steht der Tastencode
// Buch S. 231 (Anhang, Virtuelle Tastatur-Codes): 37 = Links, 39 = Rechts,
//   65 = A, 68 = D
procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  OldSpur: Integer;  // TEST: Spur vor dem Tastendruck
begin
  if not Timer1.Enabled then
  begin
    //TestStep('Клавіша ' + IntToStr(Key) + ': ігнор, гра стоїть');  // TEST
    //Exit;
  end;

  OldSpur := Spur;  // TEST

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
  TestStep('Клавіша ' + IntToStr(Key) + ': смуга ' + IntToStr(OldSpur) +
    ' -> ' + IntToStr(Spur) + ', Left ' + IntToStr(Shape4.Left));  // TEST
end;

// Ein Objekt mittig auf der ausgewählten Spur platzieren
// Buch S. 125: case-Anweisung (statt vieler if)
procedure TForm1.PlaceInLane(AShape: TShape; ALane: Integer);
begin
  case ALane of
    1: AShape.Left := 288;
    2: AShape.Left := 400;
    3: AShape.Left := 512;
  end;
end;

procedure TForm1.SpawnObject(AShape: TShape; ATop, ALane: Integer);
const
  Gap = 13;
var
  Objects: array[0..3] of TShape;
  Other: TShape;
  PreviousTop: Integer;
  SpawnArea, Overlap: TRect;
begin
  Objects[0] := Shape5;
  Objects[1] := Shape6;
  Objects[2] := Shape7;
  Objects[3] := Shape8;

  PlaceInLane(AShape, ALane);

  // Buch S. 94: repeat ... until, so lange wiederholen, bis nichts mehr überlappt
  repeat
    PreviousTop := ATop;

    SpawnArea := Rect(AShape.Left, ATop - Gap,
      AShape.Left + AShape.Width, ATop + AShape.Height + Gap);

    for Other in Objects do
    begin
      if Other = AShape then Continue;

      if IntersectRect(Overlap, SpawnArea, Other.BoundsRect) then
      begin
        ATop := Other.Top - AShape.Height - Gap;
        TestStep('  ' + ShapeName(AShape) + ' наліз на ' + ShapeName(Other) +
          ' -> Top ' + IntToStr(ATop));  // TEST
        Break;
      end;
    end;
  until ATop = PreviousTop;

  AShape.Top := ATop;
  AShape.Visible := ATop >= Shape1.Top;
  TestStep('Спавн ' + ShapeName(AShape) + ': смуга ' + IntToStr(ALane) +
    ' Top ' + IntToStr(ATop) + BoolToStr(AShape.Visible, '', ' (сховано)'));  // TEST
end;

procedure TForm1.ResetRock(ARock, AOtherRock: TShape);
var
  SpawnTop: Integer;
begin
  SpawnTop := AOtherRock.Top - Shape1.Height div 2;
  TestStep('ResetRock ' + ShapeName(ARock) + ': ' + IntToStr(AOtherRock.Top) +
    ' - 258 = ' + IntToStr(SpawnTop));  // TEST
  if SpawnTop > Shape1.Top then
  begin
    SpawnTop := Shape1.Top;
    TestStep('  занизько -> 80 (початок дороги)');  // TEST
  end;
  SpawnObject(ARock, SpawnTop, Random(3) + 1);
end;

procedure TForm1.UpdateCoin(ACoin: TShape);
begin
  if HitsPlayer(ACoin) then
  begin
    Inc(Coins);            // Buch S. 140: Inc = um 1 erhöhen
    // Buch S. 141: IntToStr = Zahl in Text umwandeln
    Label2.Caption := 'Münzen: ' + IntToStr(Coins);

    // Münze auch zum Shop-Konto dazuzählen und sofort speichern
    // Inc: https://www.freepascal.org/daily/doc/rtl/system/inc.html
    Inc(Form3.Coins);
    Form3.SaveGame;
    TestStep(ShapeName(ACoin) + ' ЗІБРАНО! Всього ' + IntToStr(Form3.Coins));  // TEST
    SpawnObject(ACoin, Shape1.Top, Random(3) + 1);
  end
  else if ACoin.Top + ACoin.Height > Shape1.Top + Shape1.Height then
  begin
    TestStep(ShapeName(ACoin) + ' пропущено (виїхала вниз)');  // TEST
    SpawnObject(ACoin, Shape1.Top, Random(3) + 1);
  end;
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
function TForm1.PassContinueQuiz: Boolean;
const
  QuestionCount = 3;
  AnswerResults: array[0..2] of TModalResult = (mrYes, mrNo, mrIgnore);
var
  Asked: set of 0..29;
  Index, Number, CorrectAnswers: Integer;
  Question: TQuestion;
  Answer: TModalResult;
begin
  Asked := [];
  CorrectAnswers := 0;
  for Number := 1 to QuestionCount do
  begin
    repeat
      Index := Random(Length(Questions));
    until not (Index in Asked);
    Include(Asked, Index);

    Question := Questions[Index];
    Answer := QuestionDlg(Format('Frage %d von %d', [Number, QuestionCount]),
      Question.Prompt + LineEnding + 'Hinweis: ' + Question.Hint, mtConfirmation,
      [AnswerResults[0], Question.Answers[0],
       AnswerResults[1], Question.Answers[1],
       AnswerResults[2], Question.Answers[2]], 0);
    TestStep('Квіз питання ' + IntToStr(Number) + ' (№ ' + IntToStr(Index) + '): ' +
      BoolToStr(Answer = AnswerResults[Question.Correct], 'правильно', 'неправильно'));  // TEST
    if Answer = AnswerResults[Question.Correct] then
      Inc(CorrectAnswers)
    else if (Answer <> AnswerResults[0]) and (Answer <> AnswerResults[1]) and
      (Answer <> AnswerResults[2]) then
      Exit(False);
  end;

  Result := CorrectAnswers = QuestionCount;
  TestStep('Квіз: ' + IntToStr(CorrectAnswers) + ' з 3 -> ' +
    BoolToStr(Result, 'пройдено', 'не пройдено'));  // TEST
  if not Result then
    ShowMessage(Format('%d von %d richtig. Zum Weiterspielen brauchst du alle drei.',
      [CorrectAnswers, QuestionCount]));
end;

procedure TForm1.ShowGameOver(ARock, AOtherRock: TShape);
const
  ScoreText: String = 'Du hast verloren. Gesammelte Münzen: %d';
  ContinueText: String = 'Weiterspielen';
  MenuText: String = 'Zum Hauptmenü';
begin
  Timer1.Enabled := False;
  TestStep('GAME OVER: ' + ShapeName(ARock) + ' врізався, таймер вимк');  // TEST

  if (QuestionDlg('Spiel vorbei', Format(ScoreText, [Coins]),
    mtWarning, [mrRetry, ContinueText, 'IsDefault',
      mrCancel, MenuText, 'IsCancel'], 0) = mrRetry) and PassContinueQuiz then
  begin
    ResetRock(ARock, AOtherRock);
    SetFocus;
    Timer1.Enabled := True;
    TestStep('Граємо далі: таймер увімк');  // TEST
  end
  else
  begin
    TestStep('У головне меню');  // TEST
    ShowMainMenu;
  end;
end;

// Bewegung der Steine und Münzen sowie Kollisionsprüfung
// Buch S. 45-48: Animation mit Timer und Shape, bei jedem Tick Top verändern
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

  ShowTest;  // TEST: jedes Bild (50x pro Sekunde) die Werte neu anzeigen
end;

end.

