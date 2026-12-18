# Lance par GitHub : installe l'app, clique sur les six boutons, verifie les copies.
$ErrorActionPreference = 'Stop'
$r = $PSScriptRoot
$p = Start-Process "$r\dist\Installer-Couleurs-Wefit.exe" -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART' -PassThru
if (-not $p.WaitForExit(60000)) { throw 'Installation trop longue.' }
if ($p.ExitCode -ne 0) { throw "Installation : code $($p.ExitCode)" }
$exe = "$env:LOCALAPPDATA\Programs\Couleurs Wefit\Couleurs Wefit.exe"
foreach ($f in $exe, "$([Environment]::GetFolderPath('Desktop'))\Couleurs Wefit.lnk", "$([Environment]::GetFolderPath('Programs'))\Couleurs Wefit.lnk") {
  if (-not (Test-Path $f)) { throw "Absent : $f" }
}
Write-Host 'Installation et raccourcis : OK'

Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Drawing, System.Windows.Forms
$app = Start-Process $exe -PassThru
try {
  for ($i = 0; $i -lt 40; $i++) { Start-Sleep -Milliseconds 250; $app.Refresh(); if ($app.MainWindowHandle -ne 0) { break } }
  if ($app.MainWindowHandle -eq 0) { throw 'La fenetre ne s''ouvre pas.' }
  $fenetre = [Windows.Automation.AutomationElement]::FromHandle($app.MainWindowHandle)
  function Read-Svg($n) { $s = [IO.File]::ReadAllText("$r\app\svg\$n.svg"); $s.Substring($s.IndexOf('<svg')).Trim() }
  $attendus = [ordered]@{
    'Copier #41d2d2' = '#41d2d2'; 'Copier #e8581e' = '#e8581e'; 'Copier #231f20' = '#231f20'
    'Copier le SVG du logo' = (Read-Svg 'logo'); 'Copier le SVG des formes' = (Read-Svg 'formes'); 'Copier le SVG du sourire' = (Read-Svg 'sourire')
  }
  foreach ($nom in $attendus.Keys) {
    $c = New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), $nom
    $b = $fenetre.FindFirst([Windows.Automation.TreeScope]::Descendants, $c)
    if ($null -eq $b) { throw "Bouton introuvable : $nom" }
    $b.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()
    Start-Sleep -Milliseconds 400
    if ([Windows.Forms.Clipboard]::GetText() -cne $attendus[$nom]) { throw "Mauvaise copie : $nom" }
    Write-Host "$nom : OK"
  }
  $e = [Windows.Forms.Screen]::PrimaryScreen.Bounds
  $image = New-Object Drawing.Bitmap $e.Width, $e.Height
  [Drawing.Graphics]::FromImage($image).CopyFromScreen(0, 0, 0, 0, $image.Size)
  $image.Save("$r\dist\capture.png")
} finally { Stop-Process -Id $app.Id -ErrorAction SilentlyContinue }
