# Compile l'application dans dist\ avec le compilateur fourni par Windows.
$ErrorActionPreference = 'Stop'
$r = $PSScriptRoot
New-Item -ItemType Directory -Force "$r\dist" | Out-Null
$options = @('/nologo', '/target:winexe', '/platform:anycpu', '/optimize+', '/codepage:65001',
  "/out:$r\dist\Couleurs Wefit.exe", "/win32icon:$r\app\couleurs.ico", "/resource:$r\app\couleurs.ico,icone",
  '/r:System.Windows.Forms.dll', '/r:System.Drawing.dll')
foreach ($n in 'logo', 'formes', 'sourire') {
  $options += "/resource:$r\app\svg\$n.svg,$n.svg"
  $options += "/resource:$r\app\apercus\$n.png,$n.png"
}
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" $options "$r\app\CouleursWefit.cs"
if ($LASTEXITCODE -ne 0) { throw 'La compilation a echoue.' }
Write-Host 'Application compilee.'
