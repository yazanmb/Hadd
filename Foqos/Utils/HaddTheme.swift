import SwiftUI

/// Brand colors for Hadd.
enum HaddPalette {
  static let cobalt = Color(hex: "2563EB")
  static let lightBackground = Color(hex: "F8FAFC")
  static let darkBackground = Color(hex: "0B1120")
}

extension Color {
  static let haddCobalt = HaddPalette.cobalt
}

/// Clean, full screen background that follows the color scheme.
struct HaddBackground: View {
  @Environment(\.colorScheme) private var colorScheme

  var body: some View {
    (colorScheme == .dark ? HaddPalette.darkBackground : HaddPalette.lightBackground)
      .ignoresSafeArea()
  }
}

extension View {
  /// Puts the Hadd background behind this view.
  func haddScreenBackground() -> some View {
    background {
      HaddBackground()
    }
  }
}
