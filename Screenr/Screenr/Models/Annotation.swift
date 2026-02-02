import Cocoa

enum AnnotationType {
    case arrow(from: CGPoint, to: CGPoint)
    case freehand(path: [CGPoint])
    case rectangle(rect: CGRect)
    case line(from: CGPoint, to: CGPoint)
}

struct Annotation {
    let type: AnnotationType
    let color: NSColor
    let lineWidth: CGFloat

    func draw() {
        NSGraphicsContext.saveGraphicsState()

        color.setStroke()
        color.setFill()

        switch type {
        case .arrow(let from, let to):
            drawArrow(from: from, to: to, lineWidth: lineWidth)

        case .freehand(let path):
            drawFreehand(path: path, lineWidth: lineWidth)

        case .rectangle(let rect):
            drawRectangle(rect: rect, lineWidth: lineWidth)

        case .line(let from, let to):
            drawLine(from: from, to: to, lineWidth: lineWidth)
        }

        NSGraphicsContext.restoreGraphicsState()
    }

    private func drawArrow(from: CGPoint, to: CGPoint, lineWidth: CGFloat) {
        let path = NSBezierPath()

        // Ligne principale
        path.move(to: from)
        path.line(to: to)
        path.lineWidth = lineWidth
        path.stroke()

        // Pointe de flèche
        let arrowLength: CGFloat = lineWidth * 3
        let arrowAngle: CGFloat = .pi / 6 // 30 degrés

        let angle = atan2(to.y - from.y, to.x - from.x)

        let arrowPath = NSBezierPath()
        arrowPath.move(to: to)

        let point1 = CGPoint(
            x: to.x - arrowLength * cos(angle - arrowAngle),
            y: to.y - arrowLength * sin(angle - arrowAngle)
        )
        arrowPath.line(to: point1)
        arrowPath.line(to: to)

        let point2 = CGPoint(
            x: to.x - arrowLength * cos(angle + arrowAngle),
            y: to.y - arrowLength * sin(angle + arrowAngle)
        )
        arrowPath.line(to: point2)
        arrowPath.line(to: to)

        arrowPath.lineWidth = lineWidth
        arrowPath.fill()
        arrowPath.stroke()
    }

    private func drawFreehand(path: [CGPoint], lineWidth: CGFloat) {
        guard path.count > 1 else { return }

        let bezierPath = NSBezierPath()
        bezierPath.move(to: path[0])

        for point in path.dropFirst() {
            bezierPath.line(to: point)
        }

        bezierPath.lineWidth = lineWidth
        bezierPath.lineCapStyle = .round
        bezierPath.lineJoinStyle = .round
        bezierPath.stroke()
    }

    private func drawRectangle(rect: CGRect, lineWidth: CGFloat) {
        let path = NSBezierPath(rect: rect)
        path.lineWidth = lineWidth
        path.stroke()
    }

    private func drawLine(from: CGPoint, to: CGPoint, lineWidth: CGFloat) {
        let path = NSBezierPath()
        path.move(to: from)
        path.line(to: to)
        path.lineWidth = lineWidth
        path.stroke()
    }
}
