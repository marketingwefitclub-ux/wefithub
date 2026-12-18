import AppKit
import UniformTypeIdentifiers

func couleur(_ hex: Int) -> NSColor {
    return NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                   green: CGFloat((hex >> 8) & 0xFF) / 255,
                   blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
}

func lireSvg(_ nom: String) -> String {
    guard let url = Bundle.main.url(forResource: nom, withExtension: "svg"),
          let texte = try? String(contentsOf: url, encoding: .utf8),
          let debut = texte.range(of: "<svg") else { return "" }
    return String(texte[debut.lowerBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
}

// Bouton arrondi qui copie un texte.
final class BoutonCopier: NSButton {
    private let libelle: String
    private let contenu: String
    private let sombre: Bool
    private var survol = false

    init(libelle: String, description: String, contenu: String, sombre: Bool) {
        self.libelle = libelle
        self.contenu = contenu
        self.sombre = sombre
        super.init(frame: .zero)
        title = libelle
        isBordered = false
        target = self
        action = #selector(copier)
        setAccessibilityLabel(description)
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: 124).isActive = true
        heightAnchor.constraint(equalToConstant: 38).isActive = true
    }
    required init?(coder: NSCoder) { fatalError("non utilise") }

    @objc private func copier() {
        let presse = NSPasteboard.general
        presse.clearContents()
        title = !contenu.isEmpty && presse.setString(contenu, forType: .string) ? "Copié ✓" : "Échec"
        needsDisplay = true
        NSObject.cancelPreviousPerformRequests(withTarget: self)
        perform(#selector(retablir), with: nil, afterDelay: 1.2)
    }
    @objc private func retablir() {
        title = libelle
        needsDisplay = true
    }

    private var contour: NSBezierPath { return NSBezierPath(roundedRect: bounds, xRadius: 8, yRadius: 8) }

    override func draw(_ dirtyRect: NSRect) {
        let fond = sombre ? couleur(survol ? 0x454041 : 0x231F20) : couleur(survol ? 0xECECEC : 0xFFFFFF)
        fond.setFill()
        contour.fill()
        let texte = NSAttributedString(string: title, attributes: [
            .font: NSFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: sombre ? NSColor.white : couleur(0x231F20)
        ])
        let t = texte.size()
        texte.draw(at: NSPoint(x: (bounds.width - t.width) / 2, y: (bounds.height - t.height) / 2))
    }
    override var focusRingMaskBounds: NSRect { return bounds }
    override func drawFocusRingMask() { contour.fill() }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { return true }
    override func resetCursorRects() { addCursorRect(bounds, cursor: .pointingHand) }
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach { removeTrackingArea($0) }
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways], owner: self, userInfo: nil))
    }
    override func mouseEntered(with event: NSEvent) { survol = true; needsDisplay = true }
    override func mouseExited(with event: NSEvent) { survol = false; needsDisplay = true }
}

// Une case de la palette : couleur ou SVG.
final class Case: NSView {
    private let fond: NSColor
    private var nomSvg = ""
    let bouton: BoutonCopier

    init(code: String, fond: Int, texte: Int) {
        self.fond = couleur(fond)
        bouton = BoutonCopier(libelle: "Copier", description: "Copier " + code, contenu: code, sombre: false)
        super.init(frame: .zero)
        let etiquette = NSTextField(labelWithString: code)
        etiquette.font = NSFont.systemFont(ofSize: 20, weight: .semibold)
        etiquette.textColor = couleur(texte)
        centrer([etiquette, bouton])
    }

    init(svg: String, description: String, fond: Int, texte: Int, sombre: Bool) {
        self.fond = couleur(fond)
        nomSvg = svg
        bouton = BoutonCopier(libelle: "Copier le SVG", description: "Copier le SVG " + description, contenu: lireSvg(svg), sombre: sombre)
        super.init(frame: .zero)
        let image = NSImageView()
        if let url = Bundle.main.url(forResource: svg, withExtension: "png") { image.image = NSImage(contentsOf: url) }
        image.imageScaling = .scaleProportionallyUpOrDown
        image.translatesAutoresizingMaskIntoConstraints = false
        image.widthAnchor.constraint(equalToConstant: 164).isActive = true
        image.heightAnchor.constraint(equalToConstant: 84).isActive = true
        let lien = NSButton(title: "Enregistrer", target: self, action: #selector(enregistrer))
        lien.isBordered = false
        lien.attributedTitle = NSAttributedString(string: "Enregistrer", attributes: [
            .font: NSFont.systemFont(ofSize: 13),
            .foregroundColor: couleur(texte),
            .underlineStyle: NSUnderlineStyle.single.rawValue
        ])
        lien.setAccessibilityLabel("Enregistrer le SVG " + description)
        centrer([image, bouton, lien])
    }
    required init?(coder: NSCoder) { fatalError("non utilise") }

    private func centrer(_ vues: [NSView]) {
        let pile = NSStackView(views: vues)
        pile.orientation = .vertical
        pile.alignment = .centerX
        pile.spacing = 12
        pile.translatesAutoresizingMaskIntoConstraints = false
        addSubview(pile)
        pile.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
        pile.centerYAnchor.constraint(equalTo: centerYAnchor).isActive = true
    }

    override func draw(_ dirtyRect: NSRect) {
        fond.setFill()
        bounds.fill()
    }

    @objc private func enregistrer() {
        guard let fenetre = window else { return }
        let panneau = NSSavePanel()
        panneau.nameFieldStringValue = "Wefit-" + nomSvg + ".svg"
        panneau.allowedContentTypes = [.svg]
        let contenu = lireSvg(nomSvg)
        panneau.beginSheetModal(for: fenetre) { reponse in
            guard reponse == .OK, let url = panneau.url else { return }
            do { try contenu.write(to: url, atomically: true, encoding: .utf8) }
            catch { NSAlert(error: error).runModal() }
        }
    }
}

// Deux rangees de trois cases, qui suivent la taille de la fenetre.
final class Palette: NSView {
    let cases = [
        Case(code: "#41d2d2", fond: 0x41D2D2, texte: 0x231F20),
        Case(code: "#e8581e", fond: 0xE8581E, texte: 0x231F20),
        Case(code: "#231f20", fond: 0x231F20, texte: 0xFFFFFF),
        Case(svg: "logo", description: "du logo", fond: 0x3A3536, texte: 0xFFFFFF, sombre: false),
        Case(svg: "formes", description: "des formes", fond: 0xFFFFFF, texte: 0x231F20, sombre: true),
        Case(svg: "sourire", description: "du sourire", fond: 0xECECEC, texte: 0x231F20, sombre: true)
    ]
    override var isFlipped: Bool { return true }
    override init(frame: NSRect) {
        super.init(frame: frame)
        cases.forEach { addSubview($0) }
    }
    required init?(coder: NSCoder) { fatalError("non utilise") }
    override func layout() {
        let milieu = (bounds.height / 2).rounded()
        for (i, c) in cases.enumerated() {
            let x0 = (bounds.width * CGFloat(i % 3) / 3).rounded()
            let x1 = (bounds.width * CGFloat(i % 3 + 1) / 3).rounded()
            c.frame = i < 3 ? NSRect(x: x0, y: 0, width: x1 - x0, height: milieu)
                            : NSRect(x: x0, y: milieu, width: x1 - x0, height: bounds.height - milieu)
        }
        super.layout()
    }
}

final class Delegue: NSObject, NSApplicationDelegate {
    private var fenetre: NSWindow!
    private let palette = Palette(frame: NSRect(x: 0, y: 0, width: 620, height: 430))

    func applicationDidFinishLaunching(_ notification: Notification) {
        creerMenu()
        fenetre = NSWindow(contentRect: palette.frame, styleMask: [.titled, .closable, .miniaturizable, .resizable],
                           backing: .buffered, defer: false)
        fenetre.title = "Couleurs Wefit"
        fenetre.isReleasedWhenClosed = false
        fenetre.contentMinSize = NSSize(width: 560, height: 400)
        fenetre.contentView = palette
        fenetre.center()
        fenetre.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.async { self.verifierSiDemande() }
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { return true }

    private func creerMenu() {
        let principal = NSMenu()
        let app = NSMenu()
        app.addItem(withTitle: "Masquer Couleurs Wefit", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        app.addItem(.separator())
        app.addItem(withTitle: "Quitter Couleurs Wefit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let fenetres = NSMenu(title: "Fenêtre")
        fenetres.addItem(withTitle: "Fermer", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        fenetres.addItem(withTitle: "Placer dans le Dock", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        for m in [app, fenetres] {
            let element = NSMenuItem()
            element.submenu = m
            principal.addItem(element)
        }
        NSApp.mainMenu = principal
    }

    // Utilise par le test GitHub : --clic <0-5> ou --capture <fichier.png>
    private func verifierSiDemande() {
        let a = CommandLine.arguments
        guard a.count == 3 else { return }
        if a[1] == "--clic", let i = Int(a[2]), palette.cases.indices.contains(i) {
            palette.cases[i].bouton.performClick(nil)
            exit(0)
        }
        if a[1] == "--capture" {
            palette.layoutSubtreeIfNeeded()
            guard let image = palette.bitmapImageRepForCachingDisplay(in: palette.bounds) else { exit(1) }
            palette.cacheDisplay(in: palette.bounds, to: image)
            guard let png = image.representation(using: .png, properties: [:]),
                  (try? png.write(to: URL(fileURLWithPath: a[2]))) != nil else { exit(1) }
            exit(0)
        }
    }
}

let application = NSApplication.shared
let delegue = Delegue()
application.delegate = delegue
application.setActivationPolicy(.regular)
application.run()
