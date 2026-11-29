import SwiftUI
import UniformTypeIdentifiers
import CoreData

struct ImportView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var folderBookmarkService: FolderBookmarkService
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @StateObject private var orchestrator = ImportOrchestrator()
    @State private var showFilePicker = false

    private var colors: ThemeColors { themeManager.colors }

    var body: some View {
        NavigationView {
            ZStack {
                colors.background.ignoresSafeArea()
                content
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // FAB-334 phase 7 (FAB-326): system close button, as in AddArticleView.
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityLabel(L10n.AddArticle.closeAccessibilityLabel)
                        .accessibilityHint(L10n.Import.closeAccessibilityHint)
                }
            }
        }
        .sheet(isPresented: $showFilePicker) {
            ImportFilePicker { url in
                guard let folderURL = folderBookmarkService.folderURL else { return }
                Task {
                    await orchestrator.importFile(at: url, folderURL: folderURL, context: viewContext)
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch orchestrator.state {
        case .idle:
            idleContent
        case .parsing:
            progressContent(message: L10n.Import.parsingMessage, progress: nil)
        case .writing(let progress):
            progressContent(message: L10n.Import.writingMessage, progress: progress)
        case .done(let imported, let skipped):
            doneContent(imported: imported, skipped: skipped)
        case .failed(let message):
            failedContent(message: message)
        }
    }

    private var idleContent: some View {
        VStack(spacing: VersoSpacing.lg) {
            Spacer()

            Image(systemName: "arrow.down.doc")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(colors.textSecondary)

            VStack(spacing: VersoSpacing.xs) {
                Text(L10n.Import.idleHeadline)
                    .font(VersoTypography.UI.listTitle)
                    .foregroundColor(colors.textPrimary)

                Text(L10n.Import.idleSubtitle)
                    .font(VersoTypography.UI.listSubtitle)
                    .foregroundColor(colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, VersoSpacing.xl)
            }

            if folderBookmarkService.folderURL == nil {
                Text(L10n.Import.idleNoFolderWarning)
                    .font(VersoTypography.UI.caption)
                    .foregroundColor(colors.accent)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, VersoSpacing.xl)
            }

            VersoPrimaryButton(L10n.Import.idleSelectFileButton, theme: colors) {
                showFilePicker = true
            }
            .padding(.horizontal, VersoSpacing.xl)
            .disabled(folderBookmarkService.folderURL == nil)

            Spacer()
        }
    }

    private func progressContent(message: String, progress: Double?) -> some View {
        VStack(spacing: VersoSpacing.lg) {
            Spacer()
            ProgressView()
                .progressViewStyle(.circular)
                .scaleEffect(1.5)
                .tint(colors.accent)
            Text(message)
                .font(VersoTypography.UI.listSubtitle)
                .foregroundColor(colors.textSecondary)
            if let progress {
                ProgressView(value: progress)
                    .tint(colors.accent)
                    .padding(.horizontal, VersoSpacing.xl)
            }
            Spacer()
        }
    }

    private func doneContent(imported: Int, skipped: Int) -> some View {
        VStack(spacing: VersoSpacing.lg) {
            Spacer()
            Image(systemName: "checkmark.circle")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(colors.accent)

            VStack(spacing: VersoSpacing.xs) {
                Text(L10n.Import.doneHeadline)
                    .font(VersoTypography.UI.listTitle)
                    .foregroundColor(colors.textPrimary)

                Text(L10n.Import.doneSummary(count: imported) + (skipped > 0 ? L10n.Import.doneSkippedSuffix(count: skipped) : "") + ".")
                    .font(VersoTypography.UI.listSubtitle)
                    .foregroundColor(colors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: VersoSpacing.sm) {
                VersoPrimaryButton(L10n.Import.doneDoneButton, theme: colors) {
                    dismiss()
                }
                .padding(.horizontal, VersoSpacing.xl)

                Button {
                    orchestrator.reset()
                } label: {
                    Text(L10n.Import.doneImportAnotherButton)
                        .font(VersoTypography.UI.input)
                        .foregroundColor(colors.accent)
                }
                .buttonStyle(.borderless)
            }

            Spacer()
        }
    }

    private func failedContent(message: String) -> some View {
        VStack(spacing: VersoSpacing.lg) {
            Spacer()
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48, weight: .light))
                .foregroundColor(colors.textSecondary)

            VStack(spacing: VersoSpacing.xs) {
                Text(L10n.Import.failedHeadline)
                    .font(VersoTypography.UI.listTitle)
                    .foregroundColor(colors.textPrimary)

                Text(message)
                    .font(VersoTypography.UI.listSubtitle)
                    .foregroundColor(colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, VersoSpacing.xl)
            }

            VersoPrimaryButton(L10n.AddArticle.failureTryAgain, theme: colors) {
                orchestrator.reset()
            }
            .padding(.horizontal, VersoSpacing.xl)

            Spacer()
        }
    }
}

// MARK: - File Picker

private struct ImportFilePicker: UIViewControllerRepresentable {
    var onFilePicked: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let types: [UTType] = [.json, .commaSeparatedText, .html]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.delegate = context.coordinator
        picker.shouldShowFileExtensions = true
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onFilePicked: onFilePicked)
    }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onFilePicked: (URL) -> Void

        init(onFilePicked: @escaping (URL) -> Void) {
            self.onFilePicked = onFilePicked
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            onFilePicked(url)
        }
    }
}
