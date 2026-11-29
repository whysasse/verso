import SwiftUI

// FAB-334 phase 7: `VersoButtonStyle` (a hand-rolled `ButtonStyle` with four variants)
// is retired. Primary and secondary CTAs are now the system's `.borderedProminent` /
// `.bordered` styles, so they pick up Liquid Glass-era press feedback, disabled
// dimming, Dynamic Type and Increase Contrast behaviour for free. The `.text` and
// `.icon` variants had no callers outside this file's preview.
//
// What these wrappers still own, on purpose:
// - the tint (the theme's accent), and
// - the prominent label colour: `theme.background` on `theme.accent`, not the
//   system's literal white -- FAB-305's contrast fix, because accent isn't
//   reliably dark enough for white in every one of the four themes.

/// Full-width primary call to action: system `.borderedProminent`, accent-tinted.
struct VersoPrimaryButton: View {
    let title: String
    let theme: ThemeColors
    let action: () -> Void

    init(_ title: String, theme: ThemeColors, action: @escaping () -> Void) {
        self.title = title
        self.theme = theme
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(VersoTypography.UI.button)
                .foregroundStyle(theme.background)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: VersoRadius.md))
        .controlSize(.large)
        .tint(theme.accent)
    }
}

/// Full-width secondary call to action: system `.bordered`, accent-tinted.
struct VersoSecondaryButton: View {
    let title: String
    let theme: ThemeColors
    let action: () -> Void

    init(_ title: String, theme: ThemeColors, action: @escaping () -> Void) {
        self.title = title
        self.theme = theme
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(VersoTypography.UI.button)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.roundedRectangle(radius: VersoRadius.md))
        .controlSize(.large)
        .tint(theme.accent)
    }
}

#Preview {
    let theme = ThemeColors.paper

    return VStack(spacing: 24) {
        VersoPrimaryButton("Save Article", theme: theme) {}

        VersoPrimaryButton("Save Article", theme: theme) {}
            .disabled(true)

        VersoSecondaryButton("Add to Library", theme: theme) {}
    }
    .padding()
}
