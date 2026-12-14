@echo off
cd /d "%~dp0"
set "src=%~dp0t_win.cs"
set "exe=%~dp0t_win.exe"

> "%src%" (
echo using System;
echo using System.Drawing;
echo using System.Runtime.InteropServices;
echo using System.Windows.Forms;
echo class Overlay : Form {
echo     [DllImport("user32.dll"^)] static extern IntPtr GetDC(IntPtr h^);
echo     [DllImport("user32.dll"^)] static extern int ReleaseDC(IntPtr h, IntPtr d^);
echo     [DllImport("gdi32.dll"^)] static extern bool StretchBlt(IntPtr d, int x1, int y1, int w1, int h1, IntPtr s, int x2, int y2, int w2, int h2, uint rop^);
echo     [DllImport("gdi32.dll"^)] static extern int SetStretchBltMode(IntPtr d, int m^);
echo     [DllImport("gdi32.dll"^)] static extern IntPtr CreateSolidBrush(uint color^);
echo     [DllImport("gdi32.dll"^)] static extern IntPtr SelectObject(IntPtr hdc, IntPtr obj^);
echo     [DllImport("gdi32.dll"^)] static extern bool DeleteObject(IntPtr obj^);
echo     [DllImport("gdi32.dll"^)] static extern bool PatBlt(IntPtr hdc, int x, int y, int w, int h, uint rop^);
echo     Timer t = new Timer(^);
echo     int tick = 0;
echo     Bitmap snap;
echo     public Overlay(^) {
echo         this.FormBorderStyle = FormBorderStyle.None;
echo         this.WindowState = FormWindowState.Maximized;
echo         this.TopMost = true;
echo         this.ShowInTaskbar = false;
echo         this.KeyPreview = true;
echo         this.DoubleBuffered = false;
echo         snap = new Bitmap(Screen.PrimaryScreen.Bounds.Width, Screen.PrimaryScreen.Bounds.Height^);
echo         using (Graphics g = Graphics.FromImage(snap^)^) {
echo             g.CopyFromScreen(0, 0, 0, 0, snap.Size^);
echo         }
echo         this.BackgroundImage = snap;
echo         this.KeyDown += (s, e^) =^> { if (e.KeyCode == Keys.G^) Application.Exit(^); };
echo         t.Interval = 15;
echo         t.Tick += OnTick;
echo         t.Start(^);
echo     }
echo     void OnTick(object s, EventArgs e^) {
echo         int w = this.Width, h = this.Height;
echo         using (Graphics g = this.CreateGraphics(^)^) {
echo             IntPtr hdc = g.GetHdc(^);
echo             SetStretchBltMode(hdc, 3^);
echo             StretchBlt(hdc, 60, 60, w - 120, h - 120, hdc, 0, 0, w, h, 0x00CC0020^);
echo             Point pt = Cursor.Position;
echo             IntPtr hIcon = SystemIcons.Error.Handle;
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
echo         Application.Run(new Overlay(^)^);
echo     }
echo }
)

"%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe" /nologo /target:winexe /r:System.Windows.Forms.dll /r:System.Drawing.dll /out:"%exe%" "%src%"
if exist "%exe%" (
    start "" /wait "%exe%"
    del "%exe%" "%src%"
)
