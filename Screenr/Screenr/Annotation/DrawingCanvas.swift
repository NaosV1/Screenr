import Cocoa

class DrawingCanvas: NSView {
    var currentTool: AnnotationTool = .arrow
    var currentColor: NSColor = .red
    var currentLineWidth: CGFloat = 3.0

    private var annotations: [Annotation] = []
    private var undoneAnnotations: [Annotation] = []

    private var isDrawing = false
    private var currentPath: [CGPoint] = []
    private var startPoint: CGPoint = .zero

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        // Dessiner toutes les annotations
        for annotation in annotations {
            annotation.draw()
        }

        // Dessiner l'annotation en cours
        if isDrawing {
            drawCurrentAnnotation()
        }
    }

    private func drawCurrentAnnotation() {
        currentColor.setStroke()
        currentColor.setFill()

        switch currentTool {
        case .arrow:
            if !currentPath.isEmpty {
                let tempAnnotation = Annotation(
                    type: .arrow(from: startPoint, to: currentPath.last ?? startPoint),
                    color: currentColor,
                    lineWidth: currentLineWidth
                )
                tempAnnotation.draw()
            }

        case .freehand:
            if currentPath.count > 1 {
                let tempAnnotation = Annotation(
                    type: .freehand(path: currentPath),
                    color: currentColor,
                    lineWidth: currentLineWidth
                )
                tempAnnotation.draw()
            }

        case .rectangle:
            if !currentPath.isEmpty {
                let rect = NSRect(
                    x: min(startPoint.x, currentPath.last?.x ?? startPoint.x),
                    y: min(startPoint.y, currentPath.last?.y ?? startPoint.y),
                    width: abs((currentPath.last?.x ?? startPoint.x) - startPoint.x),
                    height: abs((currentPath.last?.y ?? startPoint.y) - startPoint.y)
                )
                let tempAnnotation = Annotation(
                    type: .rectangle(rect: rect),
                    color: currentColor,
                    lineWidth: currentLineWidth
                )
                tempAnnotation.draw()
            }

        case .line:
            if !currentPath.isEmpty {
                let tempAnnotation = Annotation(
                    type: .line(from: startPoint, to: currentPath.last ?? startPoint),
                    color: currentColor,
                    lineWidth: currentLineWidth
                )
                tempAnnotation.draw()
            }
        }
    }

    override func mouseDown(with event: NSEvent) {
        let location = convert(event.locationInWindow, from: nil)
        isDrawing = true
        startPoint = location
        currentPath = [location]
        undoneAnnotations.removeAll() // Clear redo stack
    }

    override func mouseDragged(with event: NSEvent) {
        guard isDrawing else { return }

        let location = convert(event.locationInWindow, from: nil)
        currentPath.append(location)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        guard isDrawing else { return }

        isDrawing = false

        // Créer l'annotation finale
        let annotation: Annotation?

        switch currentTool {
        case .arrow:
            if currentPath.count >= 2 {
                annotation = Annotation(
                    type: .arrow(from: startPoint, to: currentPath.last ?? startPoint),
                    color: currentColor,
                    lineWidth: currentLineWidth
                )
            } else {
                annotation = nil
            }

        case .freehand:
            if currentPath.count > 1 {
                annotation = Annotation(
                    type: .freehand(path: currentPath),
                    color: currentColor,
                    lineWidth: currentLineWidth
                )
            } else {
                annotation = nil
            }

        case .rectangle:
            if currentPath.count >= 2 {
                let rect = NSRect(
                    x: min(startPoint.x, currentPath.last?.x ?? startPoint.x),
                    y: min(startPoint.y, currentPath.last?.y ?? startPoint.y),
                    width: abs((currentPath.last?.x ?? startPoint.x) - startPoint.x),
                    height: abs((currentPath.last?.y ?? startPoint.y) - startPoint.y)
                )
                if rect.width > 2 && rect.height > 2 {
                    annotation = Annotation(
                        type: .rectangle(rect: rect),
                        color: currentColor,
                        lineWidth: currentLineWidth
                    )
                } else {
                    annotation = nil
                }
            } else {
                annotation = nil
            }

        case .line:
            if currentPath.count >= 2 {
                annotation = Annotation(
                    type: .line(from: startPoint, to: currentPath.last ?? startPoint),
                    color: currentColor,
                    lineWidth: currentLineWidth
                )
            } else {
                annotation = nil
            }
        }

        if let annotation = annotation {
            annotations.append(annotation)
        }

        currentPath.removeAll()
        needsDisplay = true
    }

    func undo() {
        guard !annotations.isEmpty else { return }
        let removed = annotations.removeLast()
        undoneAnnotations.append(removed)
        needsDisplay = true
    }

    func redo() {
        guard !undoneAnnotations.isEmpty else { return }
        let restored = undoneAnnotations.removeLast()
        annotations.append(restored)
        needsDisplay = true
    }

    func getAnnotations() -> [Annotation] {
        return annotations
    }

    func clear() {
        annotations.removeAll()
        undoneAnnotations.removeAll()
        needsDisplay = true
    }
}
