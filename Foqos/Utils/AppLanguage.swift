import SwiftUI

/// The two languages the app ships with. Arabic is the default.
enum AppLanguage: String, CaseIterable, Identifiable {
  case arabic = "ar"
  case english = "en"

  var id: String { rawValue }

  /// Name of the language written in that language.
  var displayName: String {
    switch self {
    case .arabic:
      return "العربية"
    case .english:
      return "English"
    }
  }

  var locale: Locale {
    return Locale(identifier: rawValue)
  }

  var layoutDirection: LayoutDirection {
    return self == .arabic ? .rightToLeft : .leftToRight
  }
}

/// Single source of truth for the selected app language.
/// The value is kept in `@AppStorage`, so it also survives app restarts.
final class LanguageManager: ObservableObject {
  static let shared = LanguageManager()

  static let languageKey = "haddAppLanguage"
  static let hasChosenLanguageKey = "haddHasChosenLanguage"

  @AppStorage(LanguageManager.languageKey) private var storedLanguage: String =
    AppLanguage.arabic.rawValue
  @AppStorage(LanguageManager.hasChosenLanguageKey) private var storedHasChosen: Bool = false

  var language: AppLanguage {
    get {
      return AppLanguage(rawValue: storedLanguage) ?? .arabic
    }
    set {
      guard newValue.rawValue != storedLanguage else { return }
      storedLanguage = newValue.rawValue
      objectWillChange.send()
    }
  }

  /// False on the first launch, until the user picks a language.
  var hasChosenLanguage: Bool {
    get {
      return storedHasChosen
    }
    set {
      storedHasChosen = newValue
      objectWillChange.send()
    }
  }

  var locale: Locale {
    return language.locale
  }

  var layoutDirection: LayoutDirection {
    return language.layoutDirection
  }

  /// Localized text for a key, in the currently selected language.
  func text(_ key: String) -> String {
    return String(localized: String.LocalizationValue(key), locale: locale)
  }
}
