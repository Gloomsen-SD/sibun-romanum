// Sibun Romanum - Copyright (c) 2019-2026 Andreas Strauch - MIT
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Windows.Forms;

namespace SibunRomanum;

internal static class Program
{
    [STAThread]
    private static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.Run(new GameForm());
    }
}

internal sealed class Game
{
    public const int Size = 5, Goal = 7;
    public static readonly int[] Spread = { 0, 0, 1, 2, 2 };
    private readonly Random random = new();
    public readonly int[] Values = new int[25];
    public readonly int[] Stages = new int[25];
    public readonly bool[] Jokers = new bool[5];
    public int? Selected { get; private set; }
    public int Rolled { get; private set; }
    public int Given => Selected ?? Rolled;
    public bool Won => Array.TrueForAll(Values, v => v == Goal);

    public Game() => Reset();
    public void Reset()
    {
        for (int i = 0; i < 25; i++) { Values[i] = random.Next(1, 6); Stages[i] = 0; }
        for (int n = 1; n <= 4; n++) Jokers[n] = true;
        Selected = null;
        Rolled = random.Next(1, 5);
    }
    public void SelectJoker(int n)
    {
        if (Won || n < 1 || n > 4 || !Jokers[n]) return;
        Selected = Selected == n ? null : n;
    }
    private void Add(int i, int amount)
    {
        int total = Values[i] + amount;
        Values[i] = total <= Goal ? total : 0;
        Stages[i] = 0;
    }
    private void Hit(int i, int share)
    {
        if (Values[i] != Goal) Add(i, share);
        else if (Stages[i] < 2) Stages[i]++;
        else { Values[i] = 0; Stages[i] = 0; }
    }
    public void Play(int i)
    {
        if (i < 0 || i >= 25 || Values[i] == Goal || Won) return;
        int value = Given;
        Add(i, value);
        int row = i / Size, col = i % Size, share = Spread[value];
        if (share > 0)
        {
            if (row > 0) Hit(i - Size, share);
            if (row < Size - 1) Hit(i + Size, share);
            if (col > 0) Hit(i - 1, share);
            if (col < Size - 1) Hit(i + 1, share);
        }
        if (Selected is int n) Jokers[n] = false;
        Selected = null;
        Rolled = random.Next(1, 5);
    }
}

internal sealed class StoneButton : Control
{
    public Color StoneColor { get; set; } = Color.FromArgb(185, 173, 150);
    public bool Pressed { get; set; }
    public StoneButton()
    {
        SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint |
                 ControlStyles.OptimizedDoubleBuffer | ControlStyles.Selectable, true);
        TabStop = true;
        Cursor = Cursors.Hand;
        ForeColor = Color.FromArgb(46, 39, 29);
        Font = new Font("Georgia", 16, FontStyle.Bold);
        AccessibleRole = AccessibleRole.PushButton;
    }
    protected override void OnPaint(PaintEventArgs e)
    {
        var g = e.Graphics;
        g.SmoothingMode = SmoothingMode.AntiAlias;
        var r = ClientRectangle;
        using (var fill = new SolidBrush(StoneColor)) g.FillRectangle(fill, r);
        // Fixed seed gives each tile a stable, subtle stone-grain pattern.
        var noise = new Random(Width * 97 + Height * 13 + (Tag is int i ? i * 37 : 0));
        for (int k = 0; k < Width * Height / 24; k++)
        {
            int x = noise.Next(Math.Max(1, Width)), y = noise.Next(Math.Max(1, Height));
            using var grain = new SolidBrush(Color.FromArgb(35, noise.Next(2) == 0 ? Color.White : Color.Black));
            g.FillRectangle(grain, x, y, 1, 1);
        }
        using (var light = new Pen(Pressed ? Color.FromArgb(80, 70, 56) : Color.FromArgb(232, 223, 203), 4))
        using (var dark = new Pen(Pressed ? Color.FromArgb(232, 223, 203) : Color.FromArgb(92, 83, 69), 4))
        {
            g.DrawLine(light, 1, Height - 2, 1, 1);
            g.DrawLine(light, 1, 1, Width - 2, 1);
            g.DrawLine(dark, Width - 2, 1, Width - 2, Height - 2);
            g.DrawLine(dark, Width - 2, Height - 2, 1, Height - 2);
        }
        var textRect = new RectangleF(2, 2, Width - 4, Height - 4);
        using var format = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
        using var shadow = new SolidBrush(Color.FromArgb(243, 236, 220));
        using var ink = new SolidBrush(ForeColor);
        var offset = textRect; offset.Offset(1, 1);
        g.DrawString(Text, Font, shadow, offset, format);
        g.DrawString(Text, Font, ink, textRect, format);
        if (Focused) ControlPaint.DrawFocusRectangle(g, new Rectangle(6, 6, Width - 12, Height - 12));
    }
    protected override void OnTextChanged(EventArgs e) { base.OnTextChanged(e); Invalidate(); }
    protected override void OnGotFocus(EventArgs e) { base.OnGotFocus(e); Invalidate(); }
    protected override void OnLostFocus(EventArgs e) { base.OnLostFocus(e); Invalidate(); }
    protected override void OnKeyDown(KeyEventArgs e)
    {
        base.OnKeyDown(e);
        if (e.KeyCode is Keys.Enter or Keys.Space) { OnClick(EventArgs.Empty); e.Handled = true; e.SuppressKeyPress = true; }
    }
}

internal sealed class GameForm : Form
{
    private static readonly string[] Roman = { "N", "I", "II", "III", "IV", "V", "VI", "VII" };
    private static readonly Color BackgroundStone = Color.FromArgb(111, 102, 88);
    private static readonly Color PlainStone = Color.FromArgb(185, 173, 150);
    private static readonly Color ChosenStone = Color.FromArgb(143, 131, 112);
    private static readonly Color[] StageColors =
    {
        Color.FromArgb(143, 158, 110), Color.FromArgb(196, 163, 90), Color.FromArgb(168, 96, 76)
    };
    private readonly Game game = new();
    private readonly StoneButton[] cells = new StoneButton[25];
    private readonly StoneButton[] jokers = new StoneButton[5];
    private readonly Label status = new();
    private readonly StoneButton toggle;
    private bool roman = true;
    private string Number(int value) => roman ? Roman[value] : value.ToString();

    public GameForm()
    {
        Text = "Sibun Romanum";
        ClientSize = new Size(430, 594);
        BackColor = BackgroundStone;
        FormBorderStyle = FormBorderStyle.FixedSingle;
        MaximizeBox = false;
        StartPosition = FormStartPosition.CenterScreen;
        AutoScaleMode = AutoScaleMode.None;
        var menu = new MenuStrip();
        menu.Items.Add("Rules", null, (_, _) => ShowRules());
        menu.Items.Add("Info", null, (_, _) => MessageBox.Show(this,
            "Sibun Romanum\nVersion 1.0.0 (C#)\nAuthor: Andreas Strauch\nLicense: MIT\n.NET 8 / Windows Forms",
            "Info", MessageBoxButtons.OK, MessageBoxIcon.Information));
        MainMenuStrip = menu;
        Controls.Add(menu);

        for (int i = 0; i < 25; i++)
        {
            int index = i;
            cells[i] = Tile(32 + (i % 5) * 74, 40 + (i / 5) * 74, 68, 68, i);
            cells[i].Click += (_, _) => { game.Play(index); Draw(); };
        }
        status.SetBounds(28, 415, 374, 40);
        status.ForeColor = Color.White;
        status.Font = new Font("Georgia", 20, FontStyle.Bold);
        status.TextAlign = ContentAlignment.MiddleCenter;
        Controls.Add(status);
        for (int n = 1; n <= 4; n++)
        {
            int number = n;
            jokers[n] = Tile(73 + (n - 1) * 74, 462, 66, 54, n + 25);
            jokers[n].Click += (_, _) => { game.SelectJoker(number); Draw(); };
        }
        var newGame = Tile(44, 532, 160, 42, 30);
        newGame.Font = new Font("Georgia", 12, FontStyle.Bold);
        newGame.Text = "NEW GAME";
        newGame.Click += (_, _) => { game.Reset(); Draw(); };
        toggle = Tile(222, 532, 160, 42, 31);
        toggle.Font = new Font("Georgia", 12, FontStyle.Bold);
        toggle.Click += (_, _) => { roman = !roman; Draw(); };
        Draw();
    }
    private StoneButton Tile(int x, int y, int width, int height, int tag)
    {
        var b = new StoneButton { Bounds = new Rectangle(x, y, width, height), Tag = tag };
        Controls.Add(b);
        return b;
    }
    private void Draw()
    {
        for (int i = 0; i < 25; i++)
        {
            var b = cells[i];
            b.Text = Number(game.Values[i]);
            b.StoneColor = game.Values[i] == 7 ? StageColors[game.Stages[i]] : PlainStone;
            b.Pressed = game.Values[i] == 7;
            b.Invalidate();
        }
        for (int n = 1; n <= 4; n++)
        {
            var b = jokers[n];
            b.Visible = game.Jokers[n];
            b.Text = Number(n);
            b.Pressed = game.Selected == n;
            b.StoneColor = b.Pressed ? ChosenStone : PlainStone;
            b.Invalidate();
        }
        status.Text = game.Won ? "VICTORY!" : "NEXT   " + Number(game.Given);
        toggle.Text = roman ? "1 2 3" : "I II III";
        toggle.Invalidate();
    }
    private void ShowRules()
    {
        MessageBox.Show(this,
            $"GOAL\nBring all 25 fields to {Number(7)}.\n\n" +
            $"PLACING\nAdd NEXT ({Number(1)}–{Number(4)}) to a field. Above {Number(7)} it resets to {Number(0)}. At exactly {Number(7)} it locks.\n\n" +
            $"NEIGHBORS (up, down, left, right)\n{Number(1)} → {Number(0)}   {Number(2)} → {Number(1)}   {Number(3)} → {Number(2)}   {Number(4)} → {Number(2)}\n\n" +
            $"LOCKED FIELDS\nMoss → ochre → terracotta → reset to {Number(0)}.\n\n" +
            "JOKERS\nEach can replace NEXT once per game. Click again to deselect.",
            "Rules", MessageBoxButtons.OK, MessageBoxIcon.Information);
    }
}
