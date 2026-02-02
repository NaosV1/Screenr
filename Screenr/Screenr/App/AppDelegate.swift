import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {

    private var statusItem: NSStatusItem?
    private var hotKeyManager: HotKeyManager?
    private var captureOverlayWindow: CaptureOverlayWindow?
    private var preferencesWindow: PreferencesWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Configure l'application pour tourner en arrière-plan (sans icône Dock)
        NSApp.setActivationPolicy(.accessory)

        // Créer l'icône dans la barre de menu
        setupMenuBar()

        // Initialiser le gestionnaire de raccourcis clavier
        hotKeyManager = HotKeyManager()
        hotKeyManager?.delegate = self

        // Enregistrer le raccourci Option+Espace
        hotKeyManager?.registerHotKey()

        // Vérifier les permissions
        checkPermissions()
        
        // Demander si l'utilisateur veut lancer au démarrage
        checkLaunchAtStartup()
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotKeyManager?.unregisterHotKey()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Ne jamais terminer l'application quand une fenêtre se ferme
        // L'app doit rester en arrière-plan avec l'icône dans la barre de menu
        return false
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "camera.viewfinder", accessibilityDescription: "Screenr")
            button.image?.isTemplate = true
        }

        let menu = NSMenu()

        menu.addItem(NSMenuItem(title: "Nouvelle capture (⌥Space)", action: #selector(triggerCapture), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Préférences...", action: #selector(showPreferences), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quitter Screenr", action: #selector(quitApp), keyEquivalent: "q"))

        statusItem?.menu = menu
    }

    @objc private func triggerCapture() {
        showCaptureOverlay()
    }

    @objc private func showPreferences() {
        // Créer ou réutiliser la fenêtre de préférences
        if preferencesWindow == nil {
            preferencesWindow = PreferencesWindow()
        }
        
        preferencesWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    private func checkPermissions() {
        // Vérifier si on a déjà accès à l'enregistrement d'écran
        // On fait un test simple avec CGDisplayCreateImage qui ne demande pas la permission
        // mais échoue si elle n'est pas accordée
        let displayID = CGMainDisplayID()
        
        // Tenter de créer une petite image de test
        if CGDisplayCreateImage(displayID) != nil {
            // Si on peut créer l'image, on a la permission
            // Pas besoin d'afficher l'alerte
            return
        }
        
        // Si on arrive ici, on n'a pas la permission
        showPermissionAlert()
    }
    
    private func showPermissionAlert() {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "Permission requise"
            alert.informativeText = "Screenr a besoin de la permission d'enregistrement d'écran pour fonctionner.\n\nVeuillez l'activer dans:\nRéglages Système > Confidentialité et sécurité > Enregistrement d'écran"
            alert.alertStyle = .warning
            alert.addButton(withTitle: "Ouvrir Réglages Système")
            alert.addButton(withTitle: "Plus tard")

            let response = alert.runModal()
            if response == .alertFirstButtonReturn {
                CGRequestScreenCaptureAccess()
            }
        }
    }

    private func showCaptureOverlay() {
        // Fermer l'overlay existant si présent
        captureOverlayWindow?.close()
        captureOverlayWindow = nil

        // Créer et afficher le nouvel overlay
        captureOverlayWindow = CaptureOverlayWindow()
        captureOverlayWindow?.captureHandler = self
        captureOverlayWindow?.showOverlay()
    }
}

extension AppDelegate: HotKeyManagerDelegate {
    func hotKeyPressed() {
        showCaptureOverlay()
    }
}

extension AppDelegate: CaptureOverlayDelegate {
    func captureDidComplete(image: NSImage) {
        print("✅ Capture terminée - image: \(image.size)")
        
        // Copier dans le presse-papiers
        ClipboardManager.copyToClipboard(image: image)

        // Feedback sonore
        NSSound.beep()
        
        // Fermer la fenêtre de manière sûre
        closeCaptureWindow()
    }

    func captureDidCancel() {
        print("❌ Capture annulée")
        closeCaptureWindow()
    }
    
    private func checkLaunchAtStartup() {
        // Vérifier si on a déjà demandé
        let hasAsked = UserDefaults.standard.bool(forKey: "HasAskedLaunchAtStartup")
        
        if !hasAsked {
            // Attendre 2 secondes après le lancement pour ne pas surcharger l'utilisateur
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                let alert = NSAlert()
                alert.messageText = "Lancer Screenr au démarrage ?"
                alert.informativeText = "Voulez-vous que Screenr se lance automatiquement au démarrage de votre Mac ?\n\nVous pourrez modifier ce réglage dans les Préférences."
                alert.alertStyle = .informational
                alert.addButton(withTitle: "Oui")
                alert.addButton(withTitle: "Non")
                
                let response = alert.runModal()
                if response == .alertFirstButtonReturn {
                    // Oui - activer le lancement au démarrage
                    self.setLaunchAtStartup(enabled: true)
                }
                
                // Marquer comme demandé
                UserDefaults.standard.set(true, forKey: "HasAskedLaunchAtStartup")
            }
        }
    }
    
    func setLaunchAtStartup(enabled: Bool) {
        let bundleURL = Bundle.main.bundleURL
        let bundlePath = bundleURL.path
        
        if enabled {
            // Ajouter aux Login Items via AppleScript
            let script = """
            tell application "System Events"
                make login item at end with properties {path:"\(bundlePath)", hidden:false}
            end tell
            """
            
            if let appleScript = NSAppleScript(source: script) {
                var error: NSDictionary?
                appleScript.executeAndReturnError(&error)
                
                if error != nil {
                    print("❌ Erreur lors de l'ajout aux Login Items")
                } else {
                    print("✅ Ajouté aux Login Items")
                    UserDefaults.standard.set(true, forKey: "LaunchAtStartup")
                }
            }
        } else {
            // Retirer des Login Items
            let script = """
            tell application "System Events"
                delete login item "Screenr"
            end tell
            """
            
            if let appleScript = NSAppleScript(source: script) {
                var error: NSDictionary?
                appleScript.executeAndReturnError(&error)
                
                if error != nil {
                    print("⚠️ Erreur lors de la suppression des Login Items (peut-être déjà absent)")
                } else {
                    print("✅ Retiré des Login Items")
                }
                UserDefaults.standard.set(false, forKey: "LaunchAtStartup")
            }
        }
    }
    
    func isLaunchAtStartupEnabled() -> Bool {
        return UserDefaults.standard.bool(forKey: "LaunchAtStartup")
    }
    
    private func closeCaptureWindow() {
        // Ordre out puis libérer après un délai
        captureOverlayWindow?.orderOut(nil)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            print("🔒 Fermeture et libération de la fenêtre")
            self?.captureOverlayWindow = nil
        }
    }
}
