# Lance par GitHub : ouvre le .dmg, clique sur les six boutons, verifie les copies.
import os
import subprocess
import sys

DMG = "dist/WefitHub-Mac.dmg"
VOLUME = "/tmp/essai-couleurs-wefit"
EXE = VOLUME + "/Couleurs Wefit.app/Contents/MacOS/CouleursWefit"
ENV = dict(os.environ, LC_ALL="en_US.UTF-8")


def svg(nom):
    with open("app/svg/" + nom + ".svg", encoding="utf-8-sig", newline="") as f:
        texte = f.read()
    return texte[texte.index("<svg"):].strip()


def verifier():
    if not os.path.islink(VOLUME + "/Applications"):
        raise RuntimeError("Raccourci Applications absent")
    attendus = ["#41d2d2", "#e8581e", "#231f20", svg("logo"), svg("formes"), svg("sourire")]
    for i, attendu in enumerate(attendus):
        subprocess.run(["pbcopy"], input=b"vide", check=True)
        subprocess.run([EXE, "--clic", str(i)], check=True, timeout=40)
        recu = subprocess.run(["pbpaste"], capture_output=True, check=True, env=ENV).stdout.decode("utf-8")
        if recu != attendu:
            raise RuntimeError(f"Bouton {i + 1} : copie incorrecte ({len(recu)} caracteres, {len(attendu)} attendus)")
        print(f"Bouton {i + 1} : OK")
    subprocess.run([EXE, "--capture", os.path.abspath("dist/capture-mac.png")], check=True, timeout=40)


try:
    os.makedirs(VOLUME, exist_ok=True)
    subprocess.run(["hdiutil", "attach", DMG, "-nobrowse", "-readonly", "-mountpoint", VOLUME], check=True, timeout=60)
    try:
        verifier()
    finally:
        subprocess.run(["hdiutil", "detach", VOLUME, "-force"], check=False)
except Exception as erreur:
    print(f"::error::{erreur}")
    sys.exit(1)
