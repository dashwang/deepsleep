import SwiftUI

enum Theme {
    enum Colors {
        static let primary = Color(hex: "1A1A2E")
        static let secondary = Color(hex: "16213E")
        static let accent = Color(hex: "7B68EE")
        static let success = Color(hex: "4ECCA3")
        static let warning = Color(hex: "FF6B6B")
        static let textPrimary = Color.white
        static let textSecondary = Color(hex: "A0A0B0")
    }
    
    enum Spacing {
        static let screenPadding: CGFloat = 20
        static let cardPadding: CGFloat = 16
        static let itemSpacing: CGFloat = 12
        static let cardCornerRadius: CGFloat = 16
    }
    
    enum Font {
        static let title = Font.system(size: 28, weight: .bold)
        static let heading = Font.system(size: 20, weight: .semibold)
        static let body = Font.system(size: 16, weight: .regular)
        static let caption = Font.system(size: 12, weight: .regular)
    }
}
