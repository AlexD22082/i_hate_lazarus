unit Unit2;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls;

type

  { TForm2 }

  TForm2 = class(TForm)
    Label1: TLabel;
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    Panel4: TPanel;
    Panel5: TPanel;
    Panel6: TPanel;
    Panel7: TPanel;
    procedure FormCreate(Sender: TObject);
    procedure Panel3Click(Sender: TObject);
    procedure Panel4Click(Sender: TObject);
    procedure Panel5Click(Sender: TObject);
    procedure Panel6Click(Sender: TObject);
    procedure Panel7Click(Sender: TObject);
  private

  public

  end;

var
  Form2: TForm2;

implementation
uses Unit1, Unit3;
{$R *.lfm}

{ TForm2 }

procedure TForm2.Panel3Click(Sender: TObject);
begin
   form1.Show;
   form2.Hide;
end;

procedure TForm2.FormCreate(Sender: TObject);
begin

end;

// Shop öffnen
// ShowModal: https://lazarus-ccr.sourceforge.io/docs/lcl/forms/tcustomform.showmodal.html
procedure TForm2.Panel4Click(Sender: TObject);
begin
  Form3.ShowModal; // das Menü wartet, bis der Shop wieder zu ist
end;

// Einstellungen: Fortschritt zurücksetzen oder Testmodus an/aus
// QuestionDlg = Fenster mit eigenen Knöpfen (wie im Spiel beim Game Over)
procedure TForm2.Panel5Click(Sender: TObject);
var
  Choice: TModalResult;
begin
  Choice := QuestionDlg('Einstellungen', 'Was möchtest du tun?', mtInformation,
    [mrYes, 'Fortschritt zurücksetzen',
     mrNo, 'Testmodus an/aus',
     mrCancel, 'Zurück', 'IsCancel'], 0);

  if Choice = mrYes then
  begin
    // Sicherheitsfrage, damit man nicht aus Versehen alles löscht
    if MessageDlg('Alle Münzen und Autos löschen?', mtWarning, [mbYes, mbNo], 0) = mrYes then
    begin
      Form3.ResetProgress;
      ShowMessage('Fortschritt gelöscht.');
    end;
  end
  else if Choice = mrNo then
  begin
    Form1.TestMode := not Form1.TestMode;      // an -> aus, aus -> an
    Form1.LbTest.Visible := Form1.TestMode;
    ShowMessage('Testmodus: ' + BoolToStr(Form1.TestMode, 'AN', 'AUS'));
  end;
end;

procedure TForm2.Panel6Click(Sender: TObject);
begin
  ShowMessage('Credits:' + LineEnding +
            'Oleksii Dvorak,' + LineEnding +
            'Jan Vinichenko,' + LineEnding +
            'Amir Yekani');
end;

procedure TForm2.Panel7Click(Sender: TObject);
begin
    application.terminate;
end;

end.

