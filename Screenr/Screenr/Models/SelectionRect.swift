import Foundation
import CoreGraphics

enum ResizeHandle {
    case topLeft, top, topRight
    case left, right
    case bottomLeft, bottom, bottomRight
}

struct SelectionRect {
    var rect: CGRect

    init(rect: CGRect) {
        self.rect = rect
    }

    func getHandleRects(size: CGFloat) -> [(ResizeHandle, CGRect)] {
        let halfSize = size / 2
        var handles: [(ResizeHandle, CGRect)] = []

        // Coins
        handles.append((.topLeft, CGRect(x: rect.minX - halfSize, y: rect.maxY - halfSize, width: size, height: size)))
        handles.append((.topRight, CGRect(x: rect.maxX - halfSize, y: rect.maxY - halfSize, width: size, height: size)))
        handles.append((.bottomLeft, CGRect(x: rect.minX - halfSize, y: rect.minY - halfSize, width: size, height: size)))
        handles.append((.bottomRight, CGRect(x: rect.maxX - halfSize, y: rect.minY - halfSize, width: size, height: size)))

        // Côtés
        handles.append((.top, CGRect(x: rect.midX - halfSize, y: rect.maxY - halfSize, width: size, height: size)))
        handles.append((.bottom, CGRect(x: rect.midX - halfSize, y: rect.minY - halfSize, width: size, height: size)))
        handles.append((.left, CGRect(x: rect.minX - halfSize, y: rect.midY - halfSize, width: size, height: size)))
        handles.append((.right, CGRect(x: rect.maxX - halfSize, y: rect.midY - halfSize, width: size, height: size)))

        return handles
    }

    mutating func resize(handle: ResizeHandle, to point: CGPoint, from startPoint: CGPoint) {
        let delta = CGPoint(x: point.x - startPoint.x, y: point.y - startPoint.y)

        switch handle {
        case .topLeft:
            rect.origin.x += delta.x
            rect.size.width -= delta.x
            rect.size.height += delta.y

        case .top:
            rect.size.height += delta.y

        case .topRight:
            rect.size.width += delta.x
            rect.size.height += delta.y

        case .left:
            rect.origin.x += delta.x
            rect.size.width -= delta.x

        case .right:
            rect.size.width += delta.x

        case .bottomLeft:
            rect.origin.x += delta.x
            rect.origin.y += delta.y
            rect.size.width -= delta.x
            rect.size.height -= delta.y

        case .bottom:
            rect.origin.y += delta.y
            rect.size.height -= delta.y

        case .bottomRight:
            rect.origin.y += delta.y
            rect.size.width += delta.x
            rect.size.height -= delta.y
        }

        // S'assurer que la taille reste positive
        if rect.width < 0 {
            rect.origin.x += rect.width
            rect.size.width = -rect.width
        }
        if rect.height < 0 {
            rect.origin.y += rect.height
            rect.size.height = -rect.height
        }
    }
}
