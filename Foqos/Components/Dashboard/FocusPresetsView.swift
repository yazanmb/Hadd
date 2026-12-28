import SwiftData
import SwiftUI

/// Sheet with the ready-made focus modes.
struct FocusPresetsView: View {
  @Environment(\.dismiss) private var dismiss
  @Environment(\.modelContext) private var context
  @EnvironmentObject private var languageManager: LanguageManager

  var onCreated: ((BlockedProfiles) -> Void)? = nil

  @State private var errorMessage: String?

  private let columns = [
    GridItem(.flexible(), spacing: 12),
    GridItem(.flexible(), spacing: 12),
  ]

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(alignment: .leading, spacing: 16) {
          Text("Pick a mode. It becomes a normal profile, and you can change its apps and rules later.")
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)

          LazyVGrid(columns: columns, spacing: 12) {
            ForEach(FocusPreset.allCases) { preset in
              presetCard(preset)
            }
          }
        }
        .padding(20)
      }
      .haddScreenBackground()
      .navigationTitle(Text("Focus Presets"))
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          Button("Close") { dismiss() }
        }
      }
      .alert(
        "Could not create the profile",
        isPresented: Binding(
          get: { errorMessage != nil },
          set: { if !$0 { errorMessage = nil } }
        )
      ) {
        Button("OK", role: .cancel) {}
      } message: {
        Text(errorMessage ?? "")
      }
    }
  }

  private func presetCard(_ preset: FocusPreset) -> some View {
    Button {
      create(preset)
    } label: {
      VStack(alignment: .leading, spacing: 10) {
        Image(systemName: preset.symbolName)
          .font(.title2)
          .foregroundStyle(HaddPalette.cobalt)
          .frame(width: 44, height: 44)
          .background(
            HaddPalette.cobalt.opacity(0.12),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
          )

        Text(languageManager.text(preset.titleKey))
          .font(.headline)
          .foregroundStyle(.primary)

        Text(languageManager.text(preset.subtitleKey))
          .font(.caption)
          .foregroundStyle(.secondary)
          .multilineTextAlignment(.leading)
          .fixedSize(horizontal: false, vertical: true)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(16)
      .background(
        Color(.secondarySystemGroupedBackground),
        in: RoundedRectangle(cornerRadius: 20, style: .continuous)
      )
      .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    .buttonStyle(.plain)
    .accessibilityLabel(
      "\(languageManager.text(preset.titleKey)), \(languageManager.text(preset.subtitleKey))"
    )
  }

  private func create(_ preset: FocusPreset) {
    do {
      let profile = try preset.createProfile(in: context, languageManager: languageManager)
      UIImpactFeedbackGenerator(style: .medium).impactOccurred()
      dismiss()
      onCreated?(profile)
    } catch {
      errorMessage = error.localizedDescription
    }
  }
}

#Preview {
  FocusPresetsView()
    .environmentObject(LanguageManager.shared)
    .modelContainer(for: BlockedProfiles.self, inMemory: true)
}
