import Cocoa

class ImageProcessor {

    static func composeImage(base: NSImage, annotations: [Annotation]) -> NSImage {
        // Créer une nouvelle image avec les mêmes dimensions
        let size = base.size
        let composedImage = NSImage(size: size)

        composedImage.lockFocus()

        // Dessiner l'image de base
        base.draw(at: .zero, from: NSRect(origin: .zero, size: size), operation: .copy, fraction: 1.0)

        // Dessiner chaque annotation
        for annotation in annotations {
            annotation.draw()
        }

        composedImage.unlockFocus()

        return composedImage
    }

    static func saveImage(_ image: NSImage, to url: URL) -> Bool {
        guard let tiffData = image.tiffRepresentation,
              let bitmapImage = NSBitmapImageRep(data: tiffData),
              let pngData = bitmapImage.representation(using: .png, properties: [:]) else {
            return false
        }

        do {
            try pngData.write(to: url)
            return true
        } catch {
            print("Error saving image: \(error)")
            return false
        }
    }

    static func resizeImage(_ image: NSImage, to size: CGSize) -> NSImage {
        let resizedImage = NSImage(size: size)
        resizedImage.lockFocus()
        image.draw(in: NSRect(origin: .zero, size: size),
                   from: NSRect(origin: .zero, size: image.size),
                   operation: .copy,
                   fraction: 1.0)
        resizedImage.unlockFocus()
        return resizedImage
    }
}
