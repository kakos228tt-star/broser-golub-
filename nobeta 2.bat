@echo off
cd /d "%~dp0"
set "src=%~dp0t_rip.cs"
set "exe=%~dp0t_rip.exe"

> "%src%" (
echo using System;
echo using System.Drawing;
echo using System.Runtime.InteropServices;
echo using System.Windows.Forms;
echo class RipForm : Form {
echo     [DllImport("gdi32.dll"^)] static extern bool StretchBlt(IntPtr d, int x1, int y1, int w1, int h1, IntPtr s, int x2, int y2, int w2, int h2, uint rop^);
echo     [DllImport("gdi32.dll"^)] static extern int SetStretchBltMode(IntPtr d, int m^);
echo     [DllImport("gdi32.dll"^)] static extern IntPtr CreateSolidBrush(uint color^);
echo     [DllImport("gdi32.dll"^)] static extern IntPtr SelectObject(IntPtr hdc, IntPtr obj^);
echo     [DllImport("gdi32.dll"^)] static extern bool DeleteObject(IntPtr obj^);
echo     [DllImport("gdi32.dll"^)] static extern bool PatBlt(IntPtr hdc, int x, int y, int w, int h, uint rop^);
echo     Timer t = new Timer(^);
echo     Random rng = new Random(^);
echo     int tick = 0;
echo     Bitmap snap;
echo     public RipForm(^) {
echo         this.FormBorderStyle = FormBorderStyle.None;
echo         this.WindowState = FormWindowState.Maximized;
echo         this.TopMost = true;
echo         this.ShowInTaskbar = false;
echo         this.KeyPreview = true;
echo         snap = new Bitmap(Screen.PrimaryScreen.Bounds.Width, Screen.PrimaryScreen.Bounds.Height^);
echo         using (Graphics g = Graphics.FromImage(snap^)^) {
echo             g.CopyFromScreen(0, 0, 0, 0, snap.Size^);
echo         }
echo         this.BackgroundImage = snap;
echo         this.KeyDown += (s, e^) =^> { if (e.KeyCode == Keys.G^) Application.Exit(^); };
echo         t.Interval = 12;
echo         t.Tick += OnTick;
echo         t.Start(^);
echo     }
echo     void OnTick(object s, EventArgs e^) {
echo         int w = this.Width, h = this.Height;
echo         using (Graphics g = this.CreateGraphics(^)^) {
echo             IntPtr hdc = g.GetHdc(^);
echo             SetStretchBltMode(hdc, 3^);
echo             StretchBlt(hdc, 70, 70, w - 140, h - 140, hdc, 0, 0, w, h, 0x00CC0020^);
echo             int bandY = rng.Next(0, Math.Max(1, h - 60^)^);
echo             int bandH = rng.Next(15, 65^);
echo             int shiftX = rng.Next(-140, 141^);
echo             StretchBlt(hdc, shiftX, bandY, w, bandH, hdc, 0, bandY, w, bandH, 0x00CC0020^);
echo             if (tick %% 5 == 0^) {
echo                 int bx = rng.Next(0, Math.Max(1, w - 120^)^);
echo                 int by = rng.Next(0, Math.Max(1, h - 120^)^);
echo                 int bw = rng.Next(60, 220^);
echo                 int bh = rng.Next(40, 160^);
echo                 int dx = bx + rng.Next(-90, 91^);
echo                 int dy = by + rng.Next(-90, 91^);
echo                 StretchBlt(hdc, dx, dy, bw, bh, hdc, bx, by, bw, bh, 0x00CC0020^);
echo             }
echo             Point pt = Cursor.Position;
echo             using (Graphics g2 = Graphics.FromHdc(hdc^)^) {
echo                 g2.DrawIcon(SystemIcons.Error, pt.X - 16, pt.Y - 16^);
echo             }
echo             if (tick %% 4 == 0^) {
echo                 IntPtr br = CreateSolidBrush(0x0080FF^);
echo                 IntPtr old = SelectObject(hdc, br^);
echo                 PatBlt(hdc, 0, 0, w, h, 0x005A0049^);
echo                 SelectObject(hdc, old^);
echo                 DeleteObject(br^);
echo             }
echo             g.ReleaseHdc(hdc^);
echo         }
echo         tick++;
echo     }
echo     [STAThread]
echo     static void Main(^) {
echo         Application.Run(new RipForm(^)^);
echo     }
echo }
)

"%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe" /nologo /target:winexe /r:System.Windows.Forms.dll /r:System.Drawing.dll /out:"%exe%" "%src%"
if exist "%exe%" (
    start "" /wait "%exe%"
    del "%exe%" "%src%"
)
