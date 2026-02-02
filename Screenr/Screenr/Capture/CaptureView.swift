import Cocoa

protocol CaptureViewDelegate: AnyObject {
    func captureViewDidComplete(image: NSImage)
    func captureViewDidCancel()
}

class CaptureView: NSView {
    weak var delegate: CaptureViewDelegate?

    private var selectionRect: SelectionRect?
    private var isSelecting = false
    private var startPoint: NSPoint = .zero
    private var currentPoint: NSPoint = .zero
    private var isDraggingSelection = false
    private var dragOffset: NSPoint = .zero
    private var resizingHandle: ResizeHandle?

    private var capturedImage: NSImage?
    private var annotationToolbar: AnnotationToolbar?
    private var drawingCanvas: DrawingCanvas?

    private let handleSize: CGFloat = 8.0

    private var trackingArea: NSTrackingArea?
    
    deinit {
        print("🗑 CaptureView deinit")
        // Nettoyer explicitement les subviews
        annotationToolbar?.removeFromSuperview()
        drawingCanvas?.removeFromSuperview()
        annotationToolbar = nil
        drawingCanvas = nil
        capturedImage = nil
        
        // Supprimer tracking area
        if let area = trackingArea {
            removeTrackingArea(area)
            trackingArea = nil
        }
    }
    
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupTrackingArea()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupTrackingArea() {
        // Supprimer l'ancienne tracking area si elle existe
        if let existingArea = trackingArea {
            removeTrackingArea(existingArea)
        }
        
        trackingArea = NSTrackingArea(rect: bounds,
                                     options: [.activeAlways, .mouseMoved, .mouseEnteredAndExited],
                                     owner: self,
                                     userInfo: nil)
        if let area = trackingArea {
            addTrackingArea(area)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        // Dessiner l'overlay semi-transparent
        NSColor.black.withAlphaComponent(0.3).setFill()
        dirtyRect.fill()

        // Si une sélection existe, dessiner le rectangle de sélection
        if let rect = selectionRect {
            // Zone sélectionnée transparente (on voit l'écran en dessous)
            NSColor.clear.setFill()
            NSBezierPath(rect: rect.rect).fill()

            // Bordure blanche de la sélection
            NSColor.white.setStroke()
            let border = NSBezierPath(rect: rect.rect)
            border.lineWidth = 2.0
            border.stroke()

            // Afficher les dimensions
            drawDimensions(for: rect)
        }
    }

    private func drawDimensions(for selection: SelectionRect) {
        let rect = selection.rect
        let width = Int(rect.width)
        let height = Int(rect.height)
        let dimensionText = "\(width) × \(height)"

        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12),
            .foregroundColor: NSColor.white,
            .backgroundColor: NSColor.black.withAlphaComponent(0.7)
        ]

        let attributedString = NSAttributedString(string: dimensionText, attributes: attributes)
        let textSize = attributedString.size()

        // Positionner le texte au-dessus de la sélection
        var textOrigin = NSPoint(x: rect.midX - textSize.width / 2, y: rect.maxY + 10)

        // Ajuster si hors écran
        if textOrigin.y + textSize.height > bounds.height {
            textOrigin.y = rect.minY - textSize.height - 10
        }

        attributedString.draw(at: textOrigin)
    }

    override func mouseDown(with event: NSEvent) {
        let location = convert(event.locationInWindow, from: nil)

        // Toujours commencer une nouvelle sélection sur mouseDown
        isSelecting = true
        startPoint = location
        currentPoint = location
        selectionRect = nil
    }

    override func mouseDragged(with event: NSEvent) {
        let location = convert(event.locationInWindow, from: nil)
        currentPoint = location

        if isSelecting {
            // Créer/mettre à jour le rectangle de sélection
            let rect = NSRect(
                x: min(startPoint.x, currentPoint.x),
                y: min(startPoint.y, currentPoint.y),
                width: abs(currentPoint.x - startPoint.x),
                height: abs(currentPoint.y - startPoint.y)
            )
            selectionRect = SelectionRect(rect: rect)
        }

        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        if isSelecting {
            isSelecting = false

            // Si la sélection est valide, passer en mode annotation
            if let rect = selectionRect?.rect, rect.width > 10 && rect.height > 10 {
                print("📸 Sélection valide: \(rect)")
                setupAnnotationMode(for: rect)
            } else {
                print("❌ Sélection trop petite ou invalide")
                delegate?.captureViewDidCancel()
            }
        }
    }
    
    private func setupAnnotationMode(for rect: NSRect) {
        // Créer le canvas de dessin sur la zone sélectionnée
        drawingCanvas = DrawingCanvas(frame: rect)
        if let canvas = drawingCanvas {
            addSubview(canvas)
        }
        
        // Créer la barre d'outils avec une largeur augmentée
        let toolbarHeight: CGFloat = 50
        let toolbarWidth: CGFloat = 480  // Augmenté de 400 à 480 pour les 2 boutons
        var toolbarOrigin = NSPoint(
            x: rect.midX - toolbarWidth / 2,
            y: rect.minY - toolbarHeight - 10
        )

        // Ajuster si hors écran
        if toolbarOrigin.y < 0 {
            toolbarOrigin.y = rect.maxY + 10
        }

        let toolbarFrame = NSRect(x: toolbarOrigin.x, y: toolbarOrigin.y,
                                 width: toolbarWidth, height: toolbarHeight)

        annotationToolbar = AnnotationToolbar(frame: toolbarFrame)
        annotationToolbar?.delegate = self

        if let toolbar = annotationToolbar {
            addSubview(toolbar)
        }
    }

    func finishCapture(saveToFile: Bool = false) {
        guard let rect = selectionRect?.rect else { return }
        
        print("📸 Capture finale de la zone: \(rect)")
        
        // Masquer temporairement tout pour la capture
        annotationToolbar?.isHidden = true
        drawingCanvas?.isHidden = true
        self.needsDisplay = true
        
        // Attendre que le rendu soit terminé
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self = self else { return }
            
            // Capturer l'écran sans overlay
            self.window?.orderOut(nil)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
                guard let self = self else { return }
                
                guard let image = ScreenCapture.captureScreen(rect: rect) else {
                    print("❌ Échec de la capture d'écran")
                    self.window?.orderFront(nil)
                    self.delegate?.captureViewDidCancel()
                    return
                }
                
                print("✅ Capture réussie: \(image.size)")
                
                // Composer avec les annotations si présentes
                var finalImage = image
                if let annotations = self.drawingCanvas?.getAnnotations(), !annotations.isEmpty {
                    finalImage = ImageProcessor.composeImage(base: image, annotations: annotations)
                }
                
                if saveToFile {
                    self.saveImageToFile(finalImage)
                } else {
                    self.delegate?.captureViewDidComplete(image: finalImage)
                }
            }
        }
    }
    
    private func saveImageToFile(_ image: NSImage) {
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.png]
        
        // Utiliser le dossier de sauvegarde préféré
        if let savedPath = UserDefaults.standard.string(forKey: "SaveLocation") {
            savePanel.directoryURL = URL(fileURLWithPath: savedPath)
        }
        
        // Nom de fichier par défaut avec date et heure
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd à HH.mm.ss"
        let dateString = dateFormatter.string(from: Date())
        savePanel.nameFieldStringValue = "Capture \(dateString).png"
        savePanel.canCreateDirectories = true
        
        savePanel.begin { [weak self] response in
            if response == .OK, let url = savePanel.url {
                if ImageProcessor.saveImage(image, to: url) {
                    print("✅ Image sauvegardée: \(url.path)")
                    NSSound.beep()
                    self?.delegate?.captureViewDidCancel()
                } else {
                    print("❌ Erreur lors de la sauvegarde")
                    self?.delegate?.captureViewDidCancel()
                }
            } else {
                // Annulé
                self?.window?.orderFront(nil)
                self?.annotationToolbar?.isHidden = false
                self?.drawingCanvas?.isHidden = false
            }
        }
    }

    func undo() {
        drawingCanvas?.undo()
    }

    func redo() {
        drawingCanvas?.redo()
    }
}

extension CaptureView: AnnotationToolbarDelegate {
    func toolDidChange(tool: AnnotationTool) {
        drawingCanvas?.currentTool = tool
    }

    func colorDidChange(color: NSColor) {
        drawingCanvas?.currentColor = color
    }

    func lineWidthDidChange(width: CGFloat) {
        drawingCanvas?.currentLineWidth = width
    }

    func copyButtonPressed() {
        finishCapture(saveToFile: false)
    }
    
    func saveButtonPressed() {
        finishCapture(saveToFile: true)
    }
}
