import Cocoa

protocol CaptureOverlayDelegate: AnyObject {
    func captureDidComplete(image: NSImage)
    func captureDidCancel()
}

class CaptureOverlayWindow: NSWindow {
    weak var captureHandler: CaptureOverlayDelegate?
    private var captureView: CaptureView?
    
    deinit {
        print("🗑 CaptureOverlayWindow deinit")
    }

    init() {
        // Obtenir les dimensions de tous les écrans
        let screenFrame = NSScreen.screens.reduce(NSRect.zero) { result, screen in
            return result.union(screen.frame)
        }

        super.init(contentRect: screenFrame,
                  styleMask: [.borderless],
                  backing: .buffered,
                  defer: true)

        // Configuration de la fenêtre - simplifié au maximum
        self.level = .screenSaver
        self.backgroundColor = .clear
        self.isOpaque = false
        self.hasShadow = false
        self.ignoresMouseEvents = false
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.isReleasedWhenClosed = false

        setupCaptureView()
    }

    private func setupCaptureView() {
        guard let contentView = self.contentView else { return }

        captureView = CaptureView(frame: contentView.bounds)
        captureView?.autoresizingMask = [.width, .height]
        captureView?.delegate = self

        contentView.addSubview(captureView!)
    }

    func showOverlay() {
        self.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    override func keyDown(with event: NSEvent) {
        // ESC pour annuler
        if event.keyCode == 53 {
            print("⌨️ ESC pressé")
            captureHandler?.captureDidCancel()
        }
        // Cmd+S pour sauvegarder
        else if event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "s" {
            captureView?.finishCapture(saveToFile: true)
        }
        // Cmd+C ou Entrée pour copier
        else if (event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "c") || event.keyCode == 36 {
            captureView?.finishCapture(saveToFile: false)
        }
        // Cmd+Z pour annuler
        else if event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "z" {
            if event.modifierFlags.contains(.shift) {
                captureView?.redo()
            } else {
                captureView?.undo()
            }
        }
        else {
            super.keyDown(with: event)
        }
    }

    override var canBecomeKey: Bool {
        return true
    }

    override var canBecomeMain: Bool {
        return true
    }
}

extension CaptureOverlayWindow: CaptureViewDelegate {
    func captureViewDidComplete(image: NSImage) {
        captureHandler?.captureDidComplete(image: image)
    }

    func captureViewDidCancel() {
        captureHandler?.captureDidCancel()
    }
}
