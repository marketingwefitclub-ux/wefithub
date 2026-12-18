using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Windows.Forms;

[assembly: AssemblyTitle("Couleurs Wefit")]
[assembly: AssemblyProduct("Couleurs Wefit")]
[assembly: AssemblyCompany("Wefit.club")]
[assembly: AssemblyVersion("1.0.0.0")]

// Bouton arrondi ; reste un vrai bouton (clavier, lecteur d'ecran).
class BoutonRond : Button {
  public bool Sombre;
  bool survol;
  public BoutonRond() { SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer, true); }
  protected override void OnMouseEnter(EventArgs e) { survol = true; Invalidate(); base.OnMouseEnter(e); }
  protected override void OnMouseLeave(EventArgs e) { survol = false; Invalidate(); base.OnMouseLeave(e); }
  static GraphicsPath Arrondi(RectangleF r, float d) {
    var p = new GraphicsPath();
    p.AddArc(r.X, r.Y, d, d, 180, 90); p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
    p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90); p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
    p.CloseFigure(); return p;
  }
  protected override void OnPaint(PaintEventArgs e) {
    var g = e.Graphics;
    var noir = Color.FromArgb(35, 31, 32);
    var fond = Sombre ? (survol ? Color.FromArgb(69, 64, 65) : noir) : (survol ? Color.FromArgb(236, 236, 236) : Color.White);
    g.Clear(Parent.BackColor);
    g.SmoothingMode = SmoothingMode.AntiAlias;
    float u = Height / 46f;
    using (var p = Arrondi(new RectangleF(4 * u, 4 * u, Width - 8 * u, Height - 8 * u), 16 * u))
    using (var b = new SolidBrush(fond)) g.FillPath(b, p);
    if (Focused && ShowFocusCues)
      using (var p = Arrondi(new RectangleF(u, u, Width - 2 * u - 1, Height - 2 * u - 1), 20 * u))
      using (var s = new Pen(Parent.ForeColor, 2 * u)) g.DrawPath(s, p);
    TextRenderer.DrawText(g, Text, Font, ClientRectangle, Sombre ? Color.White : noir,
      TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
  }
}

class Palette : Form {
  readonly Panel[] cases = new Panel[6];
  readonly float u;

  int Px(float v) { return (int)Math.Round(v * u); }
  static Color Hex(string c) { return ColorTranslator.FromHtml(c); }
  static Stream Ressource(string nom) { return Assembly.GetExecutingAssembly().GetManifestResourceStream(nom); }

  static string LireSvg(string nom) {
    using (var r = new StreamReader(Ressource(nom + ".svg"), Encoding.UTF8)) {
      string s = r.ReadToEnd();
      return s.Substring(s.IndexOf("<svg", StringComparison.Ordinal)).Trim();
    }
  }

  Palette() {
    using (var g = Graphics.FromHwnd(IntPtr.Zero)) u = g.DpiX / 96f;
    AutoScaleMode = AutoScaleMode.None;
    Text = "Couleurs Wefit";
    Icon = new Icon(Ressource("icone"), SystemInformation.IconSize);
    ClientSize = new Size(Px(620), Px(430));
    MinimumSize = new Size(Px(460), Px(430));
    StartPosition = FormStartPosition.CenterScreen;

    cases[0] = CaseCouleur("#41d2d2", "#231f20");
    cases[1] = CaseCouleur("#e8581e", "#231f20");
    cases[2] = CaseCouleur("#231f20", "#ffffff");
    cases[3] = CaseSvg("logo", "du logo", "#3a3536", "#ffffff", false);
    cases[4] = CaseSvg("formes", "des formes", "#ffffff", "#231f20", true);
    cases[5] = CaseSvg("sourire", "du sourire", "#ececec", "#231f20", true);
    for (int i = 0; i < 6; i++) cases[i].TabIndex = i;
    Controls.AddRange(cases);
    Placer();
  }

  BoutonRond BoutonCopier(string libelle, string nom, string contenu, bool sombre) {
    var b = new BoutonRond { Text = libelle, AccessibleName = nom, Sombre = sombre, Size = new Size(Px(132), Px(46)),
      Cursor = Cursors.Hand, Font = new Font("Segoe UI Semibold", 14 * u, GraphicsUnit.Pixel) };
    var minuteur = new Timer { Interval = 1200 };
    minuteur.Tick += delegate { minuteur.Stop(); b.Text = libelle; };
    b.Click += delegate {
      try { Clipboard.SetDataObject(contenu, true, 5, 60); b.Text = "Copi\u00e9 \u2713"; }
      catch (ExternalException) { b.Text = "\u00c9chec"; }
      minuteur.Stop(); minuteur.Start();
    };
    return b;
  }

  Panel CaseCouleur(string code, string texte) {
    var p = new Panel { BackColor = Hex(code), ForeColor = Hex(texte) };
    p.Controls.Add(new Label { Text = code, AutoSize = false, TextAlign = ContentAlignment.MiddleCenter, Height = Px(34),
      Font = new Font("Segoe UI Semibold", 20 * u, GraphicsUnit.Pixel) });
    p.Controls.Add(BoutonCopier("Copier", "Copier " + code, code, false));
    return p;
  }

  Panel CaseSvg(string nom, string libelle, string fond, string texte, bool sombre) {
    string svg = LireSvg(nom);
    var p = new Panel { BackColor = Hex(fond), ForeColor = Hex(texte) };
    p.Controls.Add(new PictureBox { Image = Image.FromStream(Ressource(nom + ".png")), SizeMode = PictureBoxSizeMode.Zoom, Height = Px(84) });
    p.Controls.Add(BoutonCopier("Copier le SVG", "Copier le SVG " + libelle, svg, sombre));
    var lien = new LinkLabel { Text = "Enregistrer", AccessibleName = "Enregistrer le SVG " + libelle, AutoSize = false,
      TextAlign = ContentAlignment.MiddleCenter, Height = Px(22), LinkColor = Hex(texte), ActiveLinkColor = Hex(texte),
      Font = new Font("Segoe UI", 13 * u, GraphicsUnit.Pixel) };
    lien.LinkClicked += delegate {
      using (var d = new SaveFileDialog { FileName = "Wefit-" + nom + ".svg", Filter = "Fichier SVG|*.svg" }) {
        if (d.ShowDialog(this) != DialogResult.OK) return;
        try { File.WriteAllText(d.FileName, svg, new UTF8Encoding(false)); }
        catch (Exception e) {
          if (!(e is IOException || e is UnauthorizedAccessException)) throw;
          MessageBox.Show(this, "Enregistrement impossible : " + e.Message, Text, MessageBoxButtons.OK, MessageBoxIcon.Warning);
        }
      }
    };
    p.Controls.Add(lien);
    return p;
  }

  void Placer() {
    if (cases[5] == null) return;
    int w = ClientSize.Width, h = ClientSize.Height;
    for (int i = 0; i < 6; i++) {
      int col = i % 3, x = w * col / 3, y = i < 3 ? 0 : h / 2;
      var c = cases[i];
      c.SetBounds(x, y, w * (col + 1) / 3 - x, i < 3 ? h / 2 : h - h / 2);
      int ecart = Px(8), total = -ecart;
      foreach (Control k in c.Controls) total += k.Height + ecart;
      int haut = Math.Max(0, (c.Height - total) / 2);
      foreach (Control k in c.Controls) {
        if (k is Button) k.Location = new Point((c.Width - k.Width) / 2, haut);
        else { int marge = k is PictureBox ? c.Width / 10 : 0; k.SetBounds(marge, haut, c.Width - 2 * marge, k.Height); }
        haut += k.Height + ecart;
      }
    }
  }
  protected override void OnResize(EventArgs e) { base.OnResize(e); Placer(); }

  [DllImport("user32.dll")] static extern bool SetProcessDPIAware();

  [STAThread]
  static void Main() {
    SetProcessDPIAware();
    Application.EnableVisualStyles();
    Application.SetCompatibleTextRenderingDefault(false);
    Application.Run(new Palette());
  }
}
