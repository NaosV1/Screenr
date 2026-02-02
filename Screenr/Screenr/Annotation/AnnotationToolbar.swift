import Cocoa

enum AnnotationTool {
    case arrow
    case freehand
    case rectangle
    case line
}

protocol AnnotationToolbarDelegate: AnyObject {
    func toolDidChange(tool: AnnotationTool)
    func colorDidChange(color: NSColor)
    func lineWidthDidChange(width: CGFloat)
    func copyButtonPressed()
    func saveButtonPressed()
}

class AnnotationToolbar: NSView {
    weak var delegate: AnnotationToolbarDelegate?

    private var currentTool: AnnotationTool = .arrow
    private var currentColor: NSColor = .red
    private var currentLineWidth: CGFloat = 3.0

    private var toolButtons: [AnnotationTool: NSButton] = [:]
    private var colorButtons: [NSColor: NSButton] = [:]

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ dirtyRect: NSRect) {
        // Fond semi-transparent
        NSColor.black.withAlphaComponent(0.8).setFill()
        let background = NSBezierPath(roundedRect: bounds, xRadius: 8, yRadius: 8)
        background.fill()
    }

    private func setupUI() {
        var xOffset: CGFloat = 10
        let buttonSize: CGFloat = 30
        let spacing: CGFloat = 5

        // Outils de dessin
        let tools: [(AnnotationTool, String)] = [
            (.arrow, "↗"),
            (.freehand, "✏︎"),
            (.rectangle, "□"),
            (.line, "—")
        ]

        for (tool, symbol) in tools {
            let button = createToolButton(tool: tool, symbol: symbol, frame: NSRect(x: xOffset, y: 10, width: buttonSize, height: buttonSize))
            addSubview(button)
            toolButtons[tool] = button
            xOffset += buttonSize + spacing
        }

        // Séparateur
        xOffset += 10

        // Couleurs
        let colors: [NSColor] = [.red, .systemYellow, .systemGreen, .systemBlue, .black]

        for color in colors {
            let button = createColorButton(color: color, frame: NSRect(x: xOffset, y: 10, width: buttonSize, height: buttonSize))
            addSubview(button)
            colorButtons[color] = button
            xOffset += buttonSize + spacing
        }

        // Séparateur
        xOffset += 10

        // Bouton "Sauvegarder"
        let saveButton = NSButton(frame: NSRect(x: xOffset, y: 10, width: 100, height: buttonSize))
        saveButton.title = "Sauvegarder"
        saveButton.bezelStyle = .rounded
        saveButton.target = self
        saveButton.action = #selector(savePressed)
        addSubview(saveButton)
        xOffset += 105
        
        // Bouton "Copier"
        let copyButton = NSButton(frame: NSRect(x: xOffset, y: 10, width: 70, height: buttonSize))
        copyButton.title = "Copier"
        copyButton.bezelStyle = .rounded
        copyButton.target = self
        copyButton.action = #selector(copyPressed)
        addSubview(copyButton)

        // Sélectionner l'outil par défaut
        updateToolSelection()
        updateColorSelection()
    }

    private func createToolButton(tool: AnnotationTool, symbol: String, frame: NSRect) -> NSButton {
        let button = NSButton(frame: frame)
        button.title = symbol
        button.bezelStyle = .rounded
        button.target = self
        button.action = #selector(toolPressed(_:))
        button.tag = tool.hashValue
        return button
    }

    private func createColorButton(color: NSColor, frame: NSRect) -> NSButton {
        let button = NSButton(frame: frame)
        button.title = ""
        button.bezelStyle = .rounded
        button.wantsLayer = true
        button.layer?.backgroundColor = color.cgColor
        button.target = self
        button.action = #selector(colorPressed(_:))
        return button
    }

    @objc private func toolPressed(_ sender: NSButton) {
        // Déterminer l'outil basé sur le tag
        let tools: [AnnotationTool] = [.arrow, .freehand, .rectangle, .line]
        if let tool = tools.first(where: { $0.hashValue == sender.tag }) {
            currentTool = tool
            updateToolSelection()
            delegate?.toolDidChange(tool: tool)
        }
    }

    @objc private func colorPressed(_ sender: NSButton) {
        // Trouver la couleur du bouton
        if let color = colorButtons.first(where: { $0.value == sender })?.key {
            currentColor = color
            updateColorSelection()
            delegate?.colorDidChange(color: color)
        }
    }

    @objc private func copyPressed() {
        delegate?.copyButtonPressed()
    }
    
    @objc private func savePressed() {
        delegate?.saveButtonPressed()
    }

    private func updateToolSelection() {
        for (tool, button) in toolButtons {
            button.state = (tool == currentTool) ? .on : .off
        }
    }

    private func updateColorSelection() {
        for (color, button) in colorButtons {
            if color == currentColor {
                button.layer?.borderWidth = 2
                button.layer?.borderColor = NSColor.white.cgColor
            } else {
                button.layer?.borderWidth = 0
            }
        }
    }
}

// Extension pour obtenir un hash value pour AnnotationTool
extension AnnotationTool: Hashable {
    func hash(into hasher: inout Hasher) {
        switch self {
        case .arrow: hasher.combine(0)
        case .freehand: hasher.combine(1)
        case .rectangle: hasher.combine(2)
        case .line: hasher.combine(3)
        }
    }
}
