import SwiftUI

struct FolderPickerPrompt: View {
    let onChoose: () -> Void
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        VStack(spacing: VersoSpacing.sm) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 32))
                .foregroundColor(themeManager.colors.accent)

            Text(L10n.Error.noFolderHeadline)
                .font(VersoTypography.UI.listTitle)
                .foregroundColor(themeManager.colors.textPrimary)

            Text(L10n.Error.noFolderSubheadline)
                .font(VersoTypography.UI.caption)
                .foregroundColor(themeManager.colors.textSecondary)
                .multilineTextAlignment(.center)

            Button(action: onChoose) {
                Text(L10n.Error.noFolderCta)
                    .font(VersoTypography.UI.button)
                    .foregroundStyle(themeManager.colors.background)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(themeManager.colors.accent)
            .padding(.top, VersoSpacing.xs)
        }
        .padding(VersoSpacing.md)
        .frame(maxWidth: .infinity)
        .background(themeManager.colors.surface)
        .cornerRadius(VersoRadius.md)
        .overlay(
            RoundedRectangle(cornerRadius: VersoRadius.md)
                .stroke(themeManager.colors.border, lineWidth: 1)
        )
    }
}
