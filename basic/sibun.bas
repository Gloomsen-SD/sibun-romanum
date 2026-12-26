' Sibun Romanum - (c) 2019-2026 Andreas Strauch - MIT License (see LICENSE)
' QBasic 1.1:  qbasic /run sibun.bas
' FreeBASIC:   fbc -lang qb sibun.bas
DEFINT A-Z

DECLARE SUB NewGame ()
DECLARE SUB PlaceValue (i)
DECLARE SUB AddValue (i, amount)
DECLARE SUB HitField (i, share)
DECLARE SUB ShowScreen ()
DECLARE SUB ShowRules ()
DECLARE FUNCTION Num$ (v)
DECLARE FUNCTION IsWon ()
DECLARE FUNCTION GivenValue ()

DIM SHARED Fields(24), Stage(24), Used(4)
DIM SHARED Joker, Rolled, Cur, Roman

RANDOMIZE TIMER
SCREEN 0
WIDTH 80, 25
Roman = 1
COLOR 7, 0
CLS
ShowRules
NewGame

DO
  ShowScreen
  DO
    k$ = INKEY$
  LOOP WHILE k$ = ""

  IF LEN(k$) = 2 THEN
    ' arrow keys: the prefix differs between QBasic and FreeBASIC
    SELECT CASE RIGHT$(k$, 1)
      CASE "H": IF Cur >= 5 THEN Cur = Cur - 5
      CASE "P": IF Cur < 20 THEN Cur = Cur + 5
      CASE "K": IF Cur MOD 5 > 0 THEN Cur = Cur - 1
      CASE "M": IF Cur MOD 5 < 4 THEN Cur = Cur + 1
    END SELECT
  ELSE
    SELECT CASE UCASE$(k$)
      CASE CHR$(13), " ": PlaceValue Cur
      CASE "1", "2", "3", "4"
        n = VAL(k$)
        IF Used(n) = 0 AND IsWon = 0 THEN
          IF Joker = n THEN Joker = 0 ELSE Joker = n
        END IF
      CASE "R": Roman = 1 - Roman: ShowRules
      CASE "N": NewGame
      CASE CHR$(27): EXIT DO
    END SELECT
  END IF
LOOP

COLOR 7, 0
CLS
END

SUB AddValue (i, amount)
  Fields(i) = Fields(i) + amount
  IF Fields(i) > 7 THEN Fields(i) = 0
  Stage(i) = 0
END SUB

FUNCTION GivenValue
  IF Joker > 0 THEN GivenValue = Joker ELSE GivenValue = Rolled
END FUNCTION

SUB HitField (i, share)
  IF Fields(i) <> 7 THEN
    AddValue i, share
  ELSEIF Stage(i) < 2 THEN
    Stage(i) = Stage(i) + 1
  ELSE
    Fields(i) = 0
    Stage(i) = 0
  END IF
END SUB

FUNCTION IsWon
  w = 1
  FOR i = 0 TO 24
    IF Fields(i) <> 7 THEN w = 0
  NEXT i
  IsWon = w
END FUNCTION

SUB NewGame
  FOR i = 0 TO 24
    Fields(i) = INT(RND * 5) + 1
    Stage(i) = 0
  NEXT i
  FOR n = 1 TO 4
    Used(n) = 0
  NEXT n
  Joker = 0
  Cur = 12
  Rolled = INT(RND * 4) + 1
END SUB

FUNCTION Num$ (v)
  IF Roman = 0 THEN
    Num$ = LTRIM$(STR$(v))
  ELSE
    SELECT CASE v
      CASE 0: Num$ = "N"
      CASE 1: Num$ = "I"
      CASE 2: Num$ = "II"
      CASE 3: Num$ = "III"
      CASE 4: Num$ = "IV"
      CASE 5: Num$ = "V"
      CASE 6: Num$ = "VI"
      CASE 7: Num$ = "VII"
    END SELECT
  END IF
END FUNCTION

SUB PlaceValue (i)
  IF Fields(i) = 7 OR IsWon = 1 THEN EXIT SUB
  v = GivenValue
  share = v \ 2
  IF v = 3 THEN share = 2
  AddValue i, v
  IF share > 0 THEN
    IF i >= 5 THEN HitField i - 5, share
    IF i < 20 THEN HitField i + 5, share
    IF i MOD 5 > 0 THEN HitField i - 1, share
    IF i MOD 5 < 4 THEN HitField i + 1, share
  END IF
  IF Joker > 0 THEN Used(Joker) = 1
  Joker = 0
  Rolled = INT(RND * 4) + 1
END SUB

SUB ShowRules
  FOR r = 3 TO 22
    COLOR 7, 0
    LOCATE r, 43: PRINT SPACE$(37);
  NEXT r
  COLOR 14, 0: LOCATE 3, 44: PRINT "RULES";
  COLOR 7, 0
  LOCATE 5, 44: PRINT "Bring all 25 fields to "; Num$(7); ".";
  LOCATE 7, 44: PRINT "Place NEXT on a field, it is added.";
  LOCATE 8, 44: PRINT "Above "; Num$(7); " it resets to "; Num$(0); ".";
  LOCATE 9, 44: PRINT "At exactly "; Num$(7); " it is locked.";
  LOCATE 11, 44: PRINT "Neighbors receive:";
  LOCATE 12, 44: PRINT Num$(1); ">"; Num$(0); "  "; Num$(2); ">"; Num$(1); "  "; Num$(3); ">"; Num$(2); "  "; Num$(4); ">"; Num$(2);
  LOCATE 14, 44: PRINT "Shares on a locked field turn it";
  LOCATE 15, 44: PRINT "green, brown, red, then "; Num$(0); ".";
  LOCATE 17, 44: PRINT "Arrows   move";
  LOCATE 18, 44: PRINT "Enter    place value";
  LOCATE 19, 44: PRINT "1-4      joker on/off";
  LOCATE 20, 44: PRINT "R        Roman / Arabic";
  LOCATE 21, 44: PRINT "N        new game";
  LOCATE 22, 44: PRINT "Esc      quit";
END SUB

SUB ShowScreen
  COLOR 14, 0
  LOCATE 1, 3: PRINT "S I B U N   R O M A N U M";
  COLOR 8, 0
  LOCATE 2, 3: PRINT CHR$(201); STRING$(36, 205); CHR$(187);
  FOR r = 3 TO 17
    LOCATE r, 3: PRINT CHR$(186); SPACE$(36); CHR$(186);
  NEXT r
  LOCATE 18, 3: PRINT CHR$(200); STRING$(36, 205); CHR$(188);

  FOR i = 0 TO 24
    r = 3 + (i \ 5) * 3
    c = 5 + (i MOD 5) * 7
    bg = 7
    IF Fields(i) = 7 THEN
      IF Stage(i) = 0 THEN bg = 2
      IF Stage(i) = 1 THEN bg = 6
      IF Stage(i) = 2 THEN bg = 4
    END IF
    t$ = Num$(Fields(i))
    t$ = SPACE$((6 - LEN(t$)) \ 2) + t$
    t$ = LEFT$(t$ + SPACE$(6), 6)
    COLOR 0, bg
    LOCATE r, c: PRINT t$;
    LOCATE r + 1, c: PRINT SPACE$(6);
    IF i = Cur THEN
      COLOR 15, bg
      LOCATE r, c: PRINT "[";
      LOCATE r, c + 5: PRINT "]";
      LOCATE r + 1, c: PRINT STRING$(6, 223);
    END IF
  NEXT i

  COLOR 14, 0
  LOCATE 20, 3
  IF IsWon = 1 THEN
    PRINT "VICTORY!  Press N for a new game.";
  ELSE
    PRINT "NEXT:  "; Num$(GivenValue); SPACE$(20);
  END IF
  COLOR 7, 0
  LOCATE 22, 3: PRINT "Jokers:";
  FOR n = 1 TO 4
    LOCATE 22, 5 + n * 6
    IF Used(n) = 1 THEN
      COLOR 7, 0: PRINT SPACE$(5);
    ELSE
      IF Joker = n THEN COLOR 15, 1 ELSE COLOR 0, 7
      PRINT LEFT$(" " + Num$(n) + SPACE$(5), 5);
    END IF
  NEXT n
  COLOR 7, 0
END SUB
