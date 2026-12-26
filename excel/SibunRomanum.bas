Attribute VB_Name = "SibunRomanum"
' Sibun Romanum - (c) 2019-2026 Andreas Strauch - SPDX-License-Identifier: MIT
Option Explicit

Private f(24) As Integer, s(24) As Integer, used(4) As Boolean
Private joker As Integer, rolled As Integer, arabic As Boolean, ws As Worksheet

Public Sub StartSibun()
    Dim i As Integer
    Set ws = ActiveWorkbook.Worksheets.Add
    ActiveWindow.DisplayGridlines = False
    For i = 0 To 24
        Tile "c" & i, 20 + (i Mod 5) * 54, 20 + (i \ 5) * 54, 50, 50
    Next
    Tile "next", 20, 300, 266, 36
    For i = 1 To 4
        Tile "j" & i, 47 + (i - 1) * 54, 346, 50, 36
    Next
    Tile "new", 20, 394, 130, 30
    Tile "num", 156, 394, 130, 30
    NewGame
End Sub

Private Sub Tile(n As String, x As Single, y As Single, w As Single, h As Single)
    With ws.Shapes.AddShape(msoShapeBevel, x, y, w, h)
        .Name = n
        .OnAction = "SibunClick"
        .TextFrame2.TextRange.ParagraphFormat.Alignment = msoAlignCenter
        .TextFrame2.VerticalAnchor = msoAnchorMiddle
    End With
End Sub

Private Sub NewGame()
    Dim i As Integer
    Randomize
    For i = 0 To 24
        f(i) = Int(Rnd * 5) + 1: s(i) = 0
    Next
    For i = 1 To 4: used(i) = False: Next
    joker = 0
    rolled = Int(Rnd * 4) + 1
    Draw
End Sub

Public Sub SibunClick()
    Dim n As String, k As Integer
    If ws Is Nothing Then
        MsgBox "The stones have forgotten everything. Run StartSibun again."
        Exit Sub
    End If
    n = Application.Caller
    If n = "new" Then
        NewGame
        Exit Sub
    ElseIf n = "num" Then
        arabic = Not arabic
    ElseIf Left(n, 1) = "c" Then
        Play CInt(Mid(n, 2))
    ElseIf Left(n, 1) = "j" And Not Won() Then
        k = CInt(Mid(n, 2))
        If joker = k Then joker = 0 Else joker = k
    End If
    Draw
End Sub

Private Function Won() As Boolean
    Dim i As Integer
    For i = 0 To 24
        If f(i) <> 7 Then Exit Function
    Next
    Won = True
End Function

Private Function Given() As Integer
    If joker > 0 Then Given = joker Else Given = rolled
End Function

Private Sub AddValue(i As Integer, a As Integer)
    f(i) = f(i) + a
    If f(i) > 7 Then f(i) = 0
    s(i) = 0
End Sub

Private Sub Hit(i As Integer, share As Integer)
    If f(i) <> 7 Then
        AddValue i, share
    ElseIf s(i) < 2 Then
        s(i) = s(i) + 1
    Else
        f(i) = 0: s(i) = 0
    End If
End Sub

Private Sub Play(i As Integer)
    Dim v As Integer, share As Integer
    If f(i) = 7 Or Won() Then Exit Sub
    v = Given()
    share = v \ 2
    If v = 3 Then share = 2
    AddValue i, v
    If share > 0 Then
        If i >= 5 Then Hit i - 5, share
        If i < 20 Then Hit i + 5, share
        If i Mod 5 > 0 Then Hit i - 1, share
        If i Mod 5 < 4 Then Hit i + 1, share
    End If
    If joker > 0 Then used(joker) = True
    joker = 0
    rolled = Int(Rnd * 4) + 1
End Sub

Private Function Num(v As Integer) As String
    If arabic Then Num = CStr(v) Else Num = Split("N,I,II,III,IV,V,VI,VII", ",")(v)
End Function

Private Sub Paint(n As String, caption As String, color As Long)
    With ws.Shapes(n)
        .Fill.ForeColor.RGB = color
        .TextFrame2.TextRange.Text = caption
        .TextFrame2.TextRange.Font.Fill.ForeColor.RGB = RGB(46, 39, 29)
        .TextFrame2.TextRange.Font.Size = 14
        .TextFrame2.TextRange.Font.Bold = msoTrue
    End With
End Sub

Private Sub Draw()
    Dim i As Integer, c As Long, stone As Long
    stone = RGB(185, 173, 150)
    For i = 0 To 24
        c = stone
        If f(i) = 7 Then c = Choose(s(i) + 1, RGB(143, 158, 110), RGB(196, 163, 90), RGB(168, 96, 76))
        Paint "c" & i, Num(f(i)), c
    Next
    If Won() Then Paint "next", "VICTORY!", stone Else Paint "next", "NEXT  " & Num(Given()), stone
    For i = 1 To 4
        ws.Shapes("j" & i).Visible = Not used(i)
        If joker = i Then c = RGB(143, 131, 112) Else c = stone
        Paint "j" & i, Num(i), c
    Next
    Paint "new", "NEW GAME", stone
    Paint "num", IIf(arabic, "I II III", "1 2 3"), stone
End Sub
