import SwiftUI

/// Language chooser. It is shown on first launch and can be reopened from Settings.
struct LanguageSelectionView: View {
  @Environment(\.dismiss) private var dismiss
  @EnvironmentObject private var languageManager: LanguageManager

  /// When true, the screen is used as a first launch step and shows a Continue button.
  var isFirstLaunch = false

  @State private var selection: AppLanguage = .arabic

  var body: some View {
    VStack(spacing: 28) {
      Spacer(minLength: 20)

      VStack(spacing: 10) {
        Text("حَدّ")
          .font(.system(size: 40, weight: .bold))
          .foregroundStyle(HaddPalette.cobalt)

        Text("Choose your language")
          .font(.title2)
          .fontWeight(.semibold)

        if isFirstLaunch {
          Text("You can change this later in Settings.")
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
        }
      }

      VStack(spacing: 12) {
        ForEach(AppLanguage.allCases) { language in
          languageRow(language)
        }
      }
      .padding(.horizontal, 12)

      Spacer(minLength: 20)

      if isFirstLaunch {
        ActionButton(
          title: languageManager.text("Continue"), backgroundColor: HaddPalette.cobalt
        ) {
          save(selection)
          dismiss()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .haddScreenBackground()
    .onAppear {
      selection = languageManager.language
    }
  }

  private func languageRow(_ language: AppLanguage) -> some View {
    Button {
      save(language)
    } label: {
      HStack(spacing: 14) {
        VStack(alignment: .leading, spacing: 2) {
          Text(language.displayName)
            .font(.headline)
            .foregroundStyle(.primary)

          Text(languageManager.text(language == .arabic ? "Arabic" : "English"))
            .font(.caption)
            .foregroundStyle(.secondary)
        }

        Spacer()

        if languageManager.language == language {
          Image(systemName: "checkmark.circle.fill")
            .font(.title3)
            .foregroundStyle(HaddPalette.cobalt)
        } else {
          Image(systemName: "circle")
            .font(.title3)
            .foregroundStyle(.secondary)
        }
      }
      .padding(.horizontal, 18)
      .padding(.vertical, 16)
      .background(
        Color(.secondarySystemGroupedBackground),
        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
      )
      .overlay(
        RoundedRectangle(cornerRadius: 18, style: .continuous)
          .strokeBorder(
            languageManager.language == language
              ? HaddPalette.cobalt.opacity(0.6) : Color.clear,
            lineWidth: 1.5
          )
      )
      .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    .buttonStyle(.plain)
    .accessibilityAddTraits(languageManager.language == language ? [.isSelected] : [])
  }

  private func save(_ language: AppLanguage) {
    selection = language
    languageManager.language = language
    languageManager.hasChosenLanguage = true
    UIImpactFeedbackGenerator(style: .light).impactOccurred()

    if !isFirstLaunch {
      dismiss()
    }
  }
}

#Preview {
  LanguageSelectionView(isFirstLaunch: true)
    .environmentObject(LanguageManager.shared)
}
