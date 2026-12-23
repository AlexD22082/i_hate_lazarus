unit Unit3;

{ ===========================================================================
  SHOP: Hier kauft man Skins (Farben) für das Auto mit Münzen.
  Münzen, gekaufte Skins und der gewählte Skin stehen in der Datei save.txt
  (liegt im selben Ordner wie project1.exe).

  Aufbau von save.txt:
    Zeile 1: Anzahl Münzen
    Zeile 2: Nummer des gewählten Skins
    danach : pro Skin eine Zeile, 1 = gekauft, 0 = nicht gekauft
  =========================================================================== }

{$mode ObjFPC}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls;

type
  TSkin = record
    Name: string;   // Name, der im Shop steht
    Price: Integer; // Preis in Münzen (0 = gratis)
    Color: TColor;  // Farbe des Autos
  end;

const
  { =========================================================================
    HIER DIE AUTOS ÄNDERN
    Neues Auto: eine Zeile hinzufügen und die Zahl in [0..4] um 1 erhöhen.
    Farben (clRed, clBlue, ...): https://lazarus-ccr.sourceforge.io/docs/lcl/graphics/tcolor.html
    Das erste Auto (Nummer 0) sollte gratis sein, damit man immer eins hat.
    ========================================================================= }
  Skins: array[0..4] of TSkin = (
    (Name: 'Blau';    Price: 0;   Color: clBlue),
    (Name: 'Rot';     Price: 10;  Color: clRed),
    (Name: 'Grün';    Price: 25;  Color: clLime),
    (Name: 'Lila';    Price: 50;  Color: clFuchsia),
    (Name: 'Gold';    Price: 100; Color: clYellow)
  );

  SaveFileName = 'save.txt';

type

  { TForm3 }

  TForm3 = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    CoinLabel: TLabel;
    BuyButtons: array[0..High(Skins)] of TButton;
    procedure BuyButtonClick(Sender: TObject);
    procedure BackButtonClick(Sender: TObject);
    procedure UpdateShop;
  public
    Coins: Integer;                         // alle Münzen, die man hat
    Owned: array[0..High(Skins)] of Boolean; // True = Skin ist gekauft
    SelectedSkin: Integer;                  // Nummer des gewählten Skins
    procedure LoadGame;
    procedure SaveGame;
    procedure ResetProgress;
  end;

var
  Form3: TForm3;

implementation

{$R *.lfm}

{ TForm3 }

// Spielstand aus save.txt lesen
// AssignFile (= Assign): https://www.freepascal.org/daily/doc/rtl/system/assign.html
// Reset:      https://www.freepascal.org/daily/doc/rtl/system/reset.html
// ReadLn:     https://www.freepascal.org/daily/doc/rtl/system/readln.html
// Eof:        https://www.freepascal.org/daily/doc/rtl/system/eof.html
// CloseFile (= Close): https://www.freepascal.org/daily/doc/rtl/system/close.html
// FileExists: https://www.freepascal.org/daily/doc/rtl/sysutils/fileexists.html
// Anleitung:  https://wiki.freepascal.org/File_Handling_In_Pascal
procedure TForm3.LoadGame;
var
  F: TextFile;
  i, Value: Integer;
begin
  // Standardwerte, falls es noch keine Datei gibt
  Coins := 0;
  SelectedSkin := 0;
  for i := 0 to High(Skins) do
    Owned[i] := Skins[i].Price = 0; // Gratis-Skins hat man immer

  if not FileExists(SaveFileName) then
    Exit;

  AssignFile(F, SaveFileName); // Datei mit der Variable F verbinden
  Reset(F);                    // Datei zum Lesen öffnen
  ReadLn(F, Coins);            // Zeile 1: Münzen
  ReadLn(F, SelectedSkin);     // Zeile 2: gewählter Skin
  for i := 0 to High(Skins) do
    if not Eof(F) then         // Eof = Ende der Datei erreicht?
    begin
      ReadLn(F, Value);        // 1 = gekauft
      if Value = 1 then
        Owned[i] := True;
    end;
  CloseFile(F);                // Datei schließen

  // Falls die Datei kaputt ist: wieder das erste Auto nehmen
  if (SelectedSkin < 0) or (SelectedSkin > High(Skins)) or not Owned[SelectedSkin] then
    SelectedSkin := 0;
end;

// Spielstand in save.txt schreiben
// Rewrite: https://www.freepascal.org/daily/doc/rtl/system/rewrite.html
// WriteLn: https://www.freepascal.org/daily/doc/rtl/system/writeln.html
procedure TForm3.SaveGame;
var
  F: TextFile;
  i: Integer;
begin
  AssignFile(F, SaveFileName);
  Rewrite(F);                  // Datei neu anlegen (alter Inhalt wird gelöscht)
  WriteLn(F, Coins);
  WriteLn(F, SelectedSkin);
  for i := 0 to High(Skins) do
    if Owned[i] then
      WriteLn(F, 1)
    else
      WriteLn(F, 0);
  CloseFile(F);
end;

// Fortschritt löschen: Datei weg, dann LoadGame -> alles wie beim ersten Start
// DeleteFile: https://www.freepascal.org/daily/doc/rtl/sysutils/deletefile.html
procedure TForm3.ResetProgress;
begin
  DeleteFile(SaveFileName);
  LoadGame;
end;

// Shop aufbauen: für jedes Auto eine Vorschau, einen Namen und einen Knopf.
// Die Knöpfe werden im Code erzeugt, damit man nur die Liste Skins ändern muss.
// TShape:  https://lazarus-ccr.sourceforge.io/docs/lcl/extctrls/tshape.html
// TButton: https://lazarus-ccr.sourceforge.io/docs/lcl/stdctrls/tbutton.html
// Parent:  https://lazarus-ccr.sourceforge.io/docs/lcl/controls/tcontrol.parent.html
// OnClick: https://lazarus-ccr.sourceforge.io/docs/lcl/controls/tcontrol.onclick.html
// Tag:     https://www.freepascal.org/daily/doc/rtl/classes/tcomponent.tag.html
procedure TForm3.FormCreate(Sender: TObject);
var
  i: Integer;
  Preview: TShape;
  NameLabel: TLabel;
  BackButton: TButton;
begin
  LoadGame;

  Caption := 'Shop';
  Width := 420;
  Height := 90 + Length(Skins) * 60 + 60;

  // Anzeige der Münzen oben
  CoinLabel := TLabel.Create(Self);
  CoinLabel.Parent := Self;  // Parent = auf welchem Fenster es angezeigt wird
  CoinLabel.Left := 20;
  CoinLabel.Top := 20;
  CoinLabel.Font.Height := -24;

  for i := 0 to High(Skins) do
  begin
    // farbiges Quadrat = so sieht das Auto aus
    Preview := TShape.Create(Self);
    Preview.Parent := Self;
    Preview.Left := 20;
    Preview.Top := 80 + i * 60;
    Preview.Width := 45;
    Preview.Height := 45;
    Preview.Brush.Color := Skins[i].Color;

    // Name des Autos
    NameLabel := TLabel.Create(Self);
    NameLabel.Parent := Self;
    NameLabel.Left := 80;
    NameLabel.Top := 90 + i * 60;
    NameLabel.Caption := Skins[i].Name;

    // Knopf zum Kaufen oder Auswählen
    BuyButtons[i] := TButton.Create(Self);
    BuyButtons[i].Parent := Self;
    BuyButtons[i].Left := 200;
    BuyButtons[i].Top := 85 + i * 60;
    BuyButtons[i].Width := 190;
    BuyButtons[i].Height := 35;
    BuyButtons[i].Tag := i; // Tag merkt sich, zu welchem Auto der Knopf gehört
    BuyButtons[i].OnClick := @BuyButtonClick;
  end;

  // Knopf zurück ins Menü
  BackButton := TButton.Create(Self);
  BackButton.Parent := Self;
  BackButton.Left := 20;
  BackButton.Top := 80 + Length(Skins) * 60;
  BackButton.Width := 370;
  BackButton.Height := 35;
  BackButton.Caption := 'Zurück';
  BackButton.OnClick := @BackButtonClick;
end;

// Jedes Mal, wenn der Shop aufgeht, die Münzen neu anzeigen
procedure TForm3.FormShow(Sender: TObject);
begin
  UpdateShop;
end;

// Texte im Shop aktualisieren
// IntToStr: https://www.freepascal.org/daily/doc/rtl/sysutils/inttostr.html
procedure TForm3.UpdateShop;
var
  i: Integer;
begin
  CoinLabel.Caption := 'Münzen: ' + IntToStr(Coins);

  for i := 0 to High(Skins) do
    if i = SelectedSkin then
      BuyButtons[i].Caption := 'Ausgewählt'
    else if Owned[i] then
      BuyButtons[i].Caption := 'Auswählen'
    else
      BuyButtons[i].Caption := 'Kaufen: ' + IntToStr(Skins[i].Price) + ' Münzen';
end;

// Klick auf einen Kaufen/Auswählen-Knopf
// Dec:         https://www.freepascal.org/daily/doc/rtl/system/dec.html
// ShowMessage: https://lazarus-ccr.sourceforge.io/docs/lcl/dialogs/showmessage.html
procedure TForm3.BuyButtonClick(Sender: TObject);
var
  i: Integer;
begin
  i := TButton(Sender).Tag; // welches Auto wurde angeklickt?

  if Owned[i] then
    SelectedSkin := i                 // schon gekauft -> nur auswählen
  else if Coins >= Skins[i].Price then
  begin
    Dec(Coins, Skins[i].Price);       // Münzen abziehen
    Owned[i] := True;                 // jetzt gehört es uns
    SelectedSkin := i;
  end
  else
    ShowMessage('Nicht genug Münzen!');

  SaveGame;
  UpdateShop;
end;

procedure TForm3.BackButtonClick(Sender: TObject);
begin
  Close;
end;

end.
