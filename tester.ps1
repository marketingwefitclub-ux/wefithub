# Lance par GitHub : installe l'app, clique sur les six boutons, verifie les copies.
$ErrorActionPreference = 'Stop'
$r = $PSScriptRoot
$app = $null

Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
public static class Boutons {
  struct R { public int l, t, r, b; }
  delegate bool Rappel(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr p, Rappel r, IntPtr l);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr h, int m, IntPtr w, IntPtr l);
  // De haut en bas, puis de gauche a droite.
  public static IntPtr[] Lister(IntPtr fenetre) {
    var liste = new List<KeyValuePair<IntPtr, R>>();
    EnumChildWindows(fenetre, delegate(IntPtr h, IntPtr l) {
      var c = new StringBuilder(256); GetClassName(h, c, 256);
      if (c.ToString().Contains(".BUTTON.")) { R r; GetWindowRect(h, out r); liste.Add(new KeyValuePair<IntPtr, R>(h, r)); }
      return true;
    }, IntPtr.Zero);
    return liste.OrderBy(x => x.Value.t).ThenBy(x => x.Value.l).Select(x => x.Key).ToArray();
  }
  public static void Cliquer(IntPtr h) { SendMessage(h, 0x00F5, IntPtr.Zero, IntPtr.Zero); }
}
'@

function Read-Svg($n) { $s = [IO.File]::ReadAllText("$r\app\svg\$n.svg"); $s.Substring($s.IndexOf('<svg')).Trim() }

try {
  $p = Start-Process "$r\dist\Installer-Couleurs-Wefit.exe" -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART' -PassThru
  if (-not $p.WaitForExit(60000)) { throw 'Installation trop longue.' }
  if ($p.ExitCode -ne 0) { throw "Installation : code $($p.ExitCode)" }
  $exe = "$env:LOCALAPPDATA\Programs\Couleurs Wefit\Couleurs Wefit.exe"
  foreach ($f in $exe, "$([Environment]::GetFolderPath('Desktop'))\Couleurs Wefit.lnk", "$([Environment]::GetFolderPath('Programs'))\Couleurs Wefit.lnk") {
    if (-not (Test-Path $f)) { throw "Absent : $f" }
  }
  Write-Host 'Installation et raccourcis : OK'

  $app = Start-Process $exe -PassThru
  for ($i = 0; $i -lt 40; $i++) { Start-Sleep -Milliseconds 250; $app.Refresh(); if ($app.MainWindowHandle -ne 0) { break } }
  if ($app.MainWindowHandle -eq 0) { throw 'La fenetre ne s''ouvre pas.' }
  Start-Sleep 1
  $boutons = [Boutons]::Lister($app.MainWindowHandle)
  if ($boutons.Count -ne 6) { throw "6 boutons attendus, $($boutons.Count) trouves." }
  $attendus = '#41d2d2', '#e8581e', '#231f20', (Read-Svg 'logo'), (Read-Svg 'formes'), (Read-Svg 'sourire')
  for ($i = 0; $i -lt 6; $i++) {
    [Boutons]::Cliquer($boutons[$i])
    Start-Sleep -Milliseconds 400
    $recu = [Windows.Forms.Clipboard]::GetText()
    if ($recu -cne $attendus[$i]) { throw "Bouton $($i + 1) : copie incorrecte ($($recu.Length) caracteres, $($attendus[$i].Length) attendus)." }
    Write-Host "Bouton $($i + 1) : OK"
  }
  $e = [Windows.Forms.Screen]::PrimaryScreen.Bounds
  $image = New-Object Drawing.Bitmap $e.Width, $e.Height
  [Drawing.Graphics]::FromImage($image).CopyFromScreen(0, 0, 0, 0, $image.Size)
  $image.Save("$r\dist\capture.png")
} catch {
  # Affiche la cause directement dans le resume GitHub.
  Write-Host "::error::$($_.Exception.Message) (ligne $($_.InvocationInfo.ScriptLineNumber))"
  exit 1
} finally {
  if ($app) { Stop-Process -Id $app.Id -ErrorAction SilentlyContinue }
}
