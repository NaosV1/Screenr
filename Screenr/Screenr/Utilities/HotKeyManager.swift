import Cocoa
import Carbon

protocol HotKeyManagerDelegate: AnyObject {
    func hotKeyPressed()
}

class HotKeyManager {
    weak var delegate: HotKeyManagerDelegate?

    private var eventHotKey: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?

    // Option + Espace (keyCode 49 = Space, option modifier)
    private let hotKeyCode: UInt32 = 49
    private let hotKeyModifiers: UInt32 = UInt32(optionKey)

    func registerHotKey() {
        let hotKeyID = EventHotKeyID(signature: OSType("SCRN".fourCharCode), id: 1)
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))

        // Installer le gestionnaire d'événements
        InstallEventHandler(GetApplicationEventTarget(), { (_, event, userData) -> OSStatus in
            guard let userData = userData else { return noErr }
            let manager = Unmanaged<HotKeyManager>.fromOpaque(userData).takeUnretainedValue()

            var hotKeyID = EventHotKeyID()
            GetEventParameter(event,
                            UInt32(kEventParamDirectObject),
                            UInt32(typeEventHotKeyID),
                            nil,
                            MemoryLayout<EventHotKeyID>.size,
                            nil,
                            &hotKeyID)

            DispatchQueue.main.async {
                manager.delegate?.hotKeyPressed()
            }

            return noErr
        }, 1, &eventType, Unmanaged.passUnretained(self).toOpaque(), &eventHandler)

        // Enregistrer le raccourci clavier
        RegisterEventHotKey(hotKeyCode,
                          hotKeyModifiers,
                          hotKeyID,
                          GetApplicationEventTarget(),
                          0,
                          &eventHotKey)
    }

    func unregisterHotKey() {
        if let eventHotKey = eventHotKey {
            UnregisterEventHotKey(eventHotKey)
        }
        if let eventHandler = eventHandler {
            RemoveEventHandler(eventHandler)
        }
    }
}

// Extension pour convertir String en FourCharCode
extension String {
    var fourCharCode: FourCharCode {
        var result: FourCharCode = 0
        for char in self.utf8.prefix(4) {
            result = (result << 8) + FourCharCode(char)
        }
        return result
    }
}
