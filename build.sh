#!/bin/bash

# Script de compilation pour Screenr

echo "🔨 Compilation de Screenr..."

cd Screenr

# Nettoyer les builds précédents
rm -rf build/

# Compiler avec xcodebuild (si Xcode est installé)
if xcode-select -p | grep -q "Xcode.app" 2>/dev/null; then
    echo "📦 Compilation avec Xcode..."
    xcodebuild -project Screenr.xcodeproj \
               -scheme Screenr \
               -configuration Release \
               build

    if [ $? -eq 0 ]; then
        echo "✅ Compilation réussie!"
        echo "📍 Application: build/Release/Screenr.app"
        echo ""
        echo "Pour installer:"
        echo "  cp -R build/Release/Screenr.app /Applications/"
    else
        echo "❌ Erreur de compilation"
        exit 1
    fi
else
    # Compilation avec swiftc (sans Xcode)
    echo "📦 Compilation avec Swift Compiler..."

    # Créer le dossier de build
    mkdir -p build/Screenr.app/Contents/MacOS
    mkdir -p build/Screenr.app/Contents/Resources

    # Compiler tous les fichiers Swift
    swiftc -o build/Screenr.app/Contents/MacOS/Screenr \
           -target arm64-apple-macosx13.0 \
           -framework Cocoa \
           -framework Carbon \
           Screenr/App/main.swift \
           Screenr/App/AppDelegate.swift \
           Screenr/App/PreferencesWindow.swift \
           Screenr/Utilities/HotKeyManager.swift \
           Screenr/Utilities/ClipboardManager.swift \
           Screenr/Utilities/ImageProcessor.swift \
           Screenr/Capture/CaptureOverlayWindow.swift \
           Screenr/Capture/CaptureView.swift \
           Screenr/Capture/ScreenCapture.swift \
           Screenr/Models/SelectionRect.swift \
           Screenr/Models/Annotation.swift \
           Screenr/Annotation/AnnotationToolbar.swift \
           Screenr/Annotation/DrawingCanvas.swift

    if [ $? -eq 0 ]; then
        # Créer un Info.plist propre (sans variables Xcode)
        cat > build/Screenr.app/Contents/Info.plist << 'PLIST_EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleExecutable</key>
	<string>Screenr</string>
	<key>CFBundleIdentifier</key>
	<string>com.screenr.app</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>Screenr</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>LSMinimumSystemVersion</key>
	<string>13.0</string>
	<key>LSUIElement</key>
	<true/>
	<key>NSSupportsAutomaticTermination</key>
	<false/>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
	<key>NSScreenCaptureUsageDescription</key>
	<string>Screenr a besoin de l'accès à l'enregistrement d'écran pour capturer des captures d'écran.</string>
	<key>NSHighResolutionCapable</key>
	<true/>
</dict>
</plist>
PLIST_EOF

        # Créer PkgInfo
        printf "APPL????" > build/Screenr.app/Contents/PkgInfo

        # Signer l'application avec ad-hoc signature
        echo "🔐 Signature de l'application..."
        codesign --force --deep --sign - build/Screenr.app 2>/dev/null

        if [ $? -eq 0 ]; then
            echo "✅ Compilation et signature réussies!"
        else
            echo "⚠️  Compilation réussie (signature échouée, mais l'app devrait fonctionner)"
        fi

        echo "📍 Application: build/Screenr.app"
        echo ""
        
        # Installer automatiquement dans /Applications
        echo "📦 Installation dans /Applications..."
        rm -rf /Applications/Screenr.app
        cp -R build/Screenr.app /Applications/
        
        if [ $? -eq 0 ]; then
            echo "✅ Application installée dans /Applications/Screenr.app"
        else
            echo "❌ Erreur lors de l'installation"
        fi
        
        echo ""
        echo "⚠️  Note: L'application nécessite les permissions suivantes:"
        echo "  - Enregistrement d'écran (Réglages Système > Confidentialité)"
        echo "  - Accessibilité (pour le raccourci clavier)"
    else
        echo "❌ Erreur de compilation"
        exit 1
    fi
fi
