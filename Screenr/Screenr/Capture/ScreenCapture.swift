import Cocoa
import CoreGraphics

class ScreenCapture {

    static func captureScreen(rect: NSRect) -> NSImage? {
        print("🔍 ScreenCapture.captureScreen appelé pour rect: \(rect)")
        
        guard let screen = getScreen(for: rect) else {
            print("❌ Impossible de trouver l'écran pour rect: \(rect)")
            return nil
        }
        
        guard let displayID = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID else {
            print("❌ Impossible de récupérer le displayID")
            return nil
        }

        // Capturer l'écran entier
        guard let fullScreenImage = CGDisplayCreateImage(displayID) else {
            print("❌ CGDisplayCreateImage a échoué - vérifier les permissions")
            return nil
        }
        
        print("✅ Image complète capturée: \(fullScreenImage.width)x\(fullScreenImage.height)")

        // Calculer la région à extraire (coordonnées relatives à l'écran)
        let screenFrame = screen.frame
        let relativeRect = CGRect(
            x: (rect.origin.x - screenFrame.origin.x) * screen.backingScaleFactor,
            y: (screenFrame.maxY - rect.maxY) * screen.backingScaleFactor,
            width: rect.width * screen.backingScaleFactor,
            height: rect.height * screen.backingScaleFactor
        )

        print("📐 Rect relatif pour crop: \(relativeRect)")

        // Extraire la région de l'image
        guard let croppedImage = fullScreenImage.cropping(to: relativeRect) else {
            print("⚠️ Crop échoué, utilisation de l'image complète")
            // Si le crop échoue, retourner l'image complète
            return NSImage(cgImage: fullScreenImage, size: rect.size)
        }

        // Convertir en NSImage avec la taille correcte
        let image = NSImage(cgImage: croppedImage, size: rect.size)
        print("✅ Image finale: \(image.size)")
        return image
    }

    private static func getScreen(for rect: NSRect) -> NSScreen? {
        // Trouver l'écran qui contient le centre du rectangle
        let center = NSPoint(x: rect.midX, y: rect.midY)

        for screen in NSScreen.screens {
            if screen.frame.contains(center) {
                return screen
            }
        }

        return NSScreen.main
    }

    static func captureFullScreen() -> NSImage? {
        guard let mainScreen = NSScreen.main else { return nil }
        return captureScreen(rect: mainScreen.frame)
    }
}
