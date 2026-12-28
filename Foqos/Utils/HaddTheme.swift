import SwiftUI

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
