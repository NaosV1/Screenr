import Cocoa

class PreferencesWindow: NSWindow {
    
    private var saveLocationField: NSTextField!
    private var chooseButton: NSButton!
    private var hotKeyLabel: NSTextField!
    private var changeHotKeyButton: NSButton!
    private var launchAtStartupCheckbox: NSButton!
    private var isRecordingHotKey = false
    
    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 520, height: 400),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        
        self.title = ""
        self.titlebarAppearsTransparent = true
        self.isReleasedWhenClosed = false
        self.backgroundColor = NSColor.windowBackgroundColor
        self.center()
        
        setupUI()
        loadPreferences()
    }
    
    private func setupUI() {
        guard let contentView = self.contentView else { return }
        
        var yOffset: CGFloat = 270
        
        // Header avec gradient
        let headerView = NSView(frame: NSRect(x: 0, y: yOffset, width: 520, height: 80))
        headerView.wantsLayer = true
        headerView.layer?.backgroundColor = NSColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0).cgColor
        contentView.addSubview(headerView)
        
        // Titre dans le header
        let titleLabel = NSTextField(labelWithString: "Préférences Screenr")
        titleLabel.font = NSFont.systemFont(ofSize: 22, weight: .semibold)
        titleLabel.textColor = .white
        titleLabel.frame = NSRect(x: 30, y: yOffset + 30, width: 300, height: 30)
        contentView.addSubview(titleLabel)
        
        // Icône
        let iconLabel = NSTextField(labelWithString: "📸")
        iconLabel.font = NSFont.systemFont(ofSize: 32)
        iconLabel.frame = NSRect(x: 460, y: yOffset + 25, width: 40, height: 40)
        iconLabel.alignment = .center
        contentView.addSubview(iconLabel)
        
        yOffset -= 100
        
        // Section 1: Dossier de sauvegarde
        let section1 = createSectionView(
            title: "💾 Dossier de sauvegarde",
            yPosition: yOffset,
            height: 80
        )
        contentView.addSubview(section1)
        
        let saveLabel = NSTextField(labelWithString: "Les captures seront sauvegardées ici par défaut")
        saveLabel.font = NSFont.systemFont(ofSize: 12)
        saveLabel.textColor = .secondaryLabelColor
        saveLabel.frame = NSRect(x: 30, y: yOffset + 45, width: 460, height: 16)
        contentView.addSubview(saveLabel)
        
        saveLocationField = NSTextField(frame: NSRect(x: 30, y: yOffset + 15, width: 340, height: 26))
        saveLocationField.isEditable = false
        saveLocationField.isBordered = true
        saveLocationField.bezelStyle = .roundedBezel
        saveLocationField.backgroundColor = NSColor.controlBackgroundColor
        saveLocationField.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        contentView.addSubview(saveLocationField)
        
        chooseButton = NSButton(frame: NSRect(x: 380, y: yOffset + 15, width: 110, height: 26))
        chooseButton.title = "Choisir..."
        chooseButton.bezelStyle = .rounded
        chooseButton.target = self
        chooseButton.action = #selector(chooseSaveLocation)
        contentView.addSubview(chooseButton)
        
        yOffset -= 100
        
        // Section 2: Raccourci clavier
        let section2 = createSectionView(
            title: "⌨️ Raccourci clavier",
            yPosition: yOffset,
            height: 80
        )
        contentView.addSubview(section2)
        
        let hotKeyHelp = NSTextField(labelWithString: "Utilisez ce raccourci pour capturer votre écran")
        hotKeyHelp.font = NSFont.systemFont(ofSize: 12)
        hotKeyHelp.textColor = .secondaryLabelColor
        hotKeyHelp.frame = NSRect(x: 30, y: yOffset + 45, width: 460, height: 16)
        contentView.addSubview(hotKeyHelp)
        
        hotKeyLabel = NSTextField(labelWithString: "⌥ Option + Espace")
        hotKeyLabel.frame = NSRect(x: 30, y: yOffset + 15, width: 200, height: 26)
        hotKeyLabel.isEditable = false
        hotKeyLabel.isBordered = true
        hotKeyLabel.bezelStyle = .roundedBezel
        hotKeyLabel.backgroundColor = NSColor.controlBackgroundColor
        hotKeyLabel.alignment = .center
        hotKeyLabel.font = NSFont.systemFont(ofSize: 13, weight: .medium)
        contentView.addSubview(hotKeyLabel)
        
        changeHotKeyButton = NSButton(frame: NSRect(x: 240, y: yOffset + 15, width: 130, height: 26))
        changeHotKeyButton.title = "Modifier..."
        changeHotKeyButton.bezelStyle = .rounded
        changeHotKeyButton.target = self
        changeHotKeyButton.action = #selector(startRecordingHotKey)
        contentView.addSubview(changeHotKeyButton)
        
        yOffset -= 100
        
        // Section 3: Options générales
        let section3 = createSectionView(
            title: "⚙️ Options générales",
            yPosition: yOffset,
            height: 60
        )
        contentView.addSubview(section3)
        
        launchAtStartupCheckbox = NSButton(checkboxWithTitle: "Lancer Screenr au démarrage de macOS", target: self, action: #selector(launchAtStartupChanged))
        launchAtStartupCheckbox.frame = NSRect(x: 30, y: yOffset + 20, width: 460, height: 20)
        contentView.addSubview(launchAtStartupCheckbox)
        
        // Boutons du bas
        let closeButton = NSButton(frame: NSRect(x: 410, y: 20, width: 90, height: 32))
        closeButton.title = "Fermer"
        closeButton.bezelStyle = .rounded
        closeButton.target = self
        closeButton.action = #selector(closeWindow)
        closeButton.keyEquivalent = "\r"
        contentView.addSubview(closeButton)
    }
    
    private func createSectionView(title: String, yPosition: CGFloat, height: CGFloat) -> NSView {
        let sectionView = NSView(frame: NSRect(x: 20, y: yPosition, width: 480, height: height))
        sectionView.wantsLayer = true
        sectionView.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
        sectionView.layer?.cornerRadius = 8
        
        let titleLabel = NSTextField(labelWithString: title)
        titleLabel.font = NSFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.frame = NSRect(x: 10, y: height - 25, width: 460, height: 20)
        sectionView.addSubview(titleLabel)
        
        return sectionView
    }
    
    private func loadPreferences() {
        // Charger le dossier de sauvegarde
        if let savedPath = UserDefaults.standard.string(forKey: "SaveLocation") {
            saveLocationField.stringValue = savedPath
        } else {
            // Par défaut: Bureau
            let desktopPath = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first?.path ?? "~/Desktop"
            saveLocationField.stringValue = desktopPath
            UserDefaults.standard.set(desktopPath, forKey: "SaveLocation")
        }
        
        // Charger le raccourci clavier
        updateHotKeyDisplay()
        
        // Charger l'état du lancement au démarrage
        launchAtStartupCheckbox.state = UserDefaults.standard.bool(forKey: "LaunchAtStartup") ? .on : .off
    }
    
    private func updateHotKeyDisplay() {
        let keyCode = UserDefaults.standard.integer(forKey: "HotKeyCode")
        let modifiers = UserDefaults.standard.integer(forKey: "HotKeyModifiers")
        
        if keyCode == 0 {
            // Par défaut: Option + Espace
            hotKeyLabel.stringValue = "⌥ Option + Espace"
        } else {
            hotKeyLabel.stringValue = keyCodeToString(keyCode: keyCode, modifiers: modifiers)
        }
    }
    
    private func keyCodeToString(keyCode: Int, modifiers: Int) -> String {
        var result = ""
        
        // Modifiers
        if modifiers & (1 << 0) != 0 { result += "⌃ Control + " }
        if modifiers & (1 << 1) != 0 { result += "⌥ Option + " }
        if modifiers & (1 << 2) != 0 { result += "⇧ Shift + " }
        if modifiers & (1 << 3) != 0 { result += "⌘ Cmd + " }
        
        // Key
        let keyName = keyCodeToKeyName(keyCode)
        result += keyName
        
        return result
    }
    
    private func keyCodeToKeyName(_ keyCode: Int) -> String {
        switch keyCode {
        case 49: return "Espace"
        case 36: return "Entrée"
        case 48: return "Tab"
        case 51: return "Suppr"
        case 53: return "Échap"
        default: return "Touche \(keyCode)"
        }
    }
    
    @objc private func chooseSaveLocation() {
        let openPanel = NSOpenPanel()
        openPanel.canChooseFiles = false
        openPanel.canChooseDirectories = true
        openPanel.canCreateDirectories = true
        openPanel.allowsMultipleSelection = false
        openPanel.message = "Choisir le dossier pour sauvegarder les captures"
        
        openPanel.begin { [weak self] response in
            if response == .OK, let url = openPanel.url {
                let path = url.path
                self?.saveLocationField.stringValue = path
                UserDefaults.standard.set(path, forKey: "SaveLocation")
                print("📁 Nouveau dossier de sauvegarde: \(path)")
            }
        }
    }
    
    @objc private func startRecordingHotKey() {
        if isRecordingHotKey {
            // Annuler l'enregistrement
            isRecordingHotKey = false
            changeHotKeyButton.title = "Modifier..."
            hotKeyLabel.textColor = .labelColor
            updateHotKeyDisplay()
        } else {
            // Commencer l'enregistrement
            isRecordingHotKey = true
            changeHotKeyButton.title = "Annuler"
            hotKeyLabel.stringValue = "⌨️ Appuyez sur le nouveau raccourci..."
            hotKeyLabel.textColor = .systemBlue
        }
    }
    
    override func keyDown(with event: NSEvent) {
        if isRecordingHotKey {
            recordHotKey(event: event)
        } else {
            super.keyDown(with: event)
        }
    }
    
    private func recordHotKey(event: NSEvent) {
        let keyCode = Int(event.keyCode)
        var modifiers = 0
        
        if event.modifierFlags.contains(.control) { modifiers |= (1 << 0) }
        if event.modifierFlags.contains(.option) { modifiers |= (1 << 1) }
        if event.modifierFlags.contains(.shift) { modifiers |= (1 << 2) }
        if event.modifierFlags.contains(.command) { modifiers |= (1 << 3) }
        
        // Vérifier qu'il y a au moins un modifier
        if modifiers == 0 {
            NSSound.beep()
            return
        }
        
        // Sauvegarder le nouveau raccourci
        UserDefaults.standard.set(keyCode, forKey: "HotKeyCode")
        UserDefaults.standard.set(modifiers, forKey: "HotKeyModifiers")
        
        // Arrêter l'enregistrement
        isRecordingHotKey = false
        changeHotKeyButton.title = "Modifier..."
        hotKeyLabel.textColor = .labelColor
        updateHotKeyDisplay()
        
        // Afficher un message de confirmation
        let alert = NSAlert()
        alert.messageText = "Raccourci modifié"
        alert.informativeText = "Redémarrez Screenr pour que le nouveau raccourci soit actif."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.beginSheetModal(for: self)
    }
    
    @objc private func launchAtStartupChanged() {
        let enabled = launchAtStartupCheckbox.state == .on
        
        // Appeler la méthode de AppDelegate
        if let appDelegate = NSApp.delegate as? AppDelegate {
            appDelegate.setLaunchAtStartup(enabled: enabled)
        }
    }
    
    @objc private func closeWindow() {
        self.close()
    }
    
    override var canBecomeKey: Bool {
        return true
    }
    
    override var canBecomeMain: Bool {
        return true
    }
}
