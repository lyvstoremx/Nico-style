import SwiftUI

enum Theme {
    static let bg = Color(hex: 0x05080D)
    static let card = Color(hex: 0x0B1622)
    static let border = Color(hex: 0x1E4A63)
    static let cyan = Color(hex: 0x2ED9F2)
    static let deep = Color(hex: 0x0E7C93)
    static let text = Color(hex: 0xE8F4F8)
    static let dim = Color(hex: 0x6B8496)
    static let ok = Color(hex: 0x3BE08A)
    static let bad = Color(hex: 0xFF5A6E)

    static func font(_ size: CGFloat, _ face: Face = .bold) -> Font {
        .custom(face.rawValue, size: size)
    }

    enum Face: String {
        case bold = "AvenirNextCondensed-Bold"
        case demi = "AvenirNextCondensed-DemiBold"
        case medium = "AvenirNextCondensed-Medium"
        case regular = "AvenirNextCondensed-Regular"
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}

extension View {
    func tracked(_ v: CGFloat) -> some View { kerning(v) }
}
