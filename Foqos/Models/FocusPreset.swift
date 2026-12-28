import Foundation
import SwiftData
import SwiftUI

/// Ready-made focus modes. Each preset creates a normal `BlockedProfiles`
/// record, so every existing feature (unlocks, schedules, insights) keeps working.
enum FocusPreset: String, CaseIterable, Identifiable {
  case study
  case work
  case prayer
  case sleep

  var id: String { rawValue }

  /// English source string, also the localization key.
  var titleKey: String {
    switch self {
    case .study:
      return "Study"
    case .work:
      return "Work"
    case .prayer:
      return "Prayer"
    case .sleep:
      return "Sleep"
    }
  }

  var subtitleKey: String {
    switch self {
    case .study:
      return "Deep reading and revision without notifications."
    case .work:
      return "Focus on tasks and keep chats away."
    case .prayer:
      return "A short, calm block around prayer time."
    case .sleep:
      return "Wind down and keep the phone quiet at night."
    }
  }

  var symbolName: String {
    switch self {
    case .study:
      return "book.closed.fill"
    case .work:
      return "briefcase.fill"
    case .prayer:
      return "moon.stars.fill"
    case .sleep:
      return "bed.double.fill"
    }
  }

  var enableBreaks: Bool {
    switch self {
    case .study, .work:
      return true
    case .prayer, .sleep:
      return false
    }
  }

  var breakTimeInMinutes: Int {
    return 5
  }

  var allowMultipleBreaks: Bool {
    return self == .work
  }

  var enableHardMode: Bool {
    switch self {
    case .prayer, .sleep:
      return true
    case .study, .work:
      return false
    }
  }

  var hardModeDurationInMinutes: Int {
    switch self {
    case .prayer:
      return 10
    case .sleep:
      return 60
    default:
      return 30
    }
  }

  var enableBlockAppInstallation: Bool {
    return self == .sleep
  }

  /// Creates the profile with the preset defaults. The user can edit it afterwards.
  @discardableResult
  func createProfile(in context: ModelContext, languageManager: LanguageManager) throws
    -> BlockedProfiles
  {
    let draft = BlockedProfileDraft()
    draft.name = languageManager.text(titleKey)
    draft.selectedStrategy = ManualBlockingStrategy()
    draft.enableBreaks = enableBreaks
    draft.breakTimeInMinutes = breakTimeInMinutes
    draft.allowMultipleBreaks = allowMultipleBreaks
    draft.enableHardMode = enableHardMode
    draft.hardModeDurationInMinutes = hardModeDurationInMinutes
    draft.enableBlockAppInstallation = enableBlockAppInstallation
    draft.enableEmergencyUnblock = true
    draft.enableLiveActivity = true

    return try draft.save(existingProfile: nil, in: context)
  }
}
