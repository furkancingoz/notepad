//
//  WelcomeView.swift
//  notepad
//
//  Welcome screen with recent documents like Xcode/TextEdit
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct WelcomeView: View {
    @Environment(\.openDocument) private var openDocument
    @Environment(\.newDocument) private var newDocument
    @Environment(\.dismissWindow) private var dismissWindow

    @State private var recentDocuments: [URL] = []
    @State private var hoveredURL: URL? = nil

    var body: some View {
        HStack(spacing: 0) {
            // Left Panel - Logo & Actions
            VStack(spacing: 24) {
                Spacer()

                // App Icon & Name
                VStack(spacing: 12) {
                    Image(systemName: "doc.text.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.blue.gradient)

                    Text("Notepad")
                        .font(.system(size: 28, weight: .semibold))

                    Text("Simple. Fast. Focused.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Action Buttons
                VStack(spacing: 12) {
                    WelcomeButton(
                        title: "New Document",
                        subtitle: "Create a new text file",
                        icon: "doc.badge.plus",
                        color: .blue
                    ) {
                        createNewDocument()
                    }

                    WelcomeButton(
                        title: "Open...",
                        subtitle: "Open an existing file",
                        icon: "folder",
                        color: .orange
                    ) {
                        openExistingDocument()
                    }
                }
                .padding(.horizontal, 24)

                Spacer()

                // Keyboard shortcuts hint
                VStack(spacing: 4) {
                    Text("⌘N New  •  ⌘O Open")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding(.bottom, 20)
            }
            .frame(width: 280)
            .background(Color(nsColor: .windowBackgroundColor))

            // Divider
            Divider()

            // Right Panel - Recent Documents
            VStack(alignment: .leading, spacing: 0) {
                // Header
                HStack {
                    Text("Recent Documents")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    Spacer()

                    if !recentDocuments.isEmpty {
                        Button("Clear") {
                            clearRecentDocuments()
                        }
                        .buttonStyle(.plain)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 12)

                Divider()
                    .padding(.horizontal, 20)

                // Recent Documents List
                if recentDocuments.isEmpty {
                    VStack(spacing: 12) {
                        Spacer()
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 40))
                            .foregroundStyle(.quaternary)
                        Text("No Recent Documents")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Documents you open will appear here")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(recentDocuments, id: \.self) { url in
                                RecentDocumentRow(
                                    url: url,
                                    isHovered: hoveredURL == url,
                                    onOpen: { openRecentDocument(url) },
                                    onRemove: { removeFromRecent(url) }
                                )
                                .onHover { isHovered in
                                    hoveredURL = isHovered ? url : nil
                                }
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                    }
                }
            }
            .frame(minWidth: 320)
            .background(Color(nsColor: .textBackgroundColor).opacity(0.5))
        }
        .frame(width: 640, height: 420)
        .onAppear {
            loadRecentDocuments()
        }
    }

    // MARK: - Actions

    private func createNewDocument() {
        newDocument(NotepadDocument())
    }

    private func openExistingDocument() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.plainText, .utf8PlainText, .text]

        if panel.runModal() == .OK, let url = panel.url {
            Task {
                do {
                    try await openDocument(at: url)
                    addToRecentDocuments(url)
                } catch {
                    print("Failed to open document: \(error)")
                }
            }
        }
    }

    private func openRecentDocument(_ url: URL) {
        Task {
            do {
                try await openDocument(at: url)
                // Move to top of recents
                addToRecentDocuments(url)
            } catch {
                // File might not exist anymore
                removeFromRecent(url)
            }
        }
    }

    // MARK: - Recent Documents Management

    private func loadRecentDocuments() {
        if let urls = UserDefaults.standard.array(forKey: "recentDocuments") as? [String] {
            recentDocuments = urls.compactMap { URL(string: $0) }.filter { FileManager.default.fileExists(atPath: $0.path) }
        }
    }

    private func addToRecentDocuments(_ url: URL) {
        var urls = recentDocuments
        urls.removeAll { $0 == url }
        urls.insert(url, at: 0)
        urls = Array(urls.prefix(10)) // Keep only 10 recent
        recentDocuments = urls
        saveRecentDocuments()
    }

    private func removeFromRecent(_ url: URL) {
        recentDocuments.removeAll { $0 == url }
        saveRecentDocuments()
    }

    private func clearRecentDocuments() {
        recentDocuments = []
        saveRecentDocuments()
    }

    private func saveRecentDocuments() {
        let urls = recentDocuments.map { $0.absoluteString }
        UserDefaults.standard.set(urls, forKey: "recentDocuments")
    }
}

// MARK: - Welcome Button

struct WelcomeButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundStyle(color)
                    .frame(width: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.primary)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isHovered ? Color(nsColor: .selectedContentBackgroundColor).opacity(0.3) : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}

// MARK: - Recent Document Row

struct RecentDocumentRow: View {
    let url: URL
    let isHovered: Bool
    let onOpen: () -> Void
    let onRemove: () -> Void

    private var fileName: String {
        url.deletingPathExtension().lastPathComponent
    }

    private var fileExtension: String {
        url.pathExtension.isEmpty ? "txt" : url.pathExtension
    }

    private var folderPath: String {
        let path = url.deletingLastPathComponent().path
        return path.replacingOccurrences(of: NSHomeDirectory(), with: "~")
    }

    private var fileIcon: String {
        switch fileExtension.lowercased() {
        case "md", "markdown": return "text.badge.checkmark"
        case "json": return "curlybraces"
        case "xml", "html": return "chevron.left.forwardslash.chevron.right"
        case "swift": return "swift"
        case "py": return "paintbrush"
        case "js": return "j.square"
        case "css": return "paintpalette"
        case "sh": return "terminal"
        case "yaml", "yml": return "list.bullet.indent"
        case "log": return "doc.text.magnifyingglass"
        default: return "doc.text"
        }
    }

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: 12) {
                // File Icon
                Image(systemName: fileIcon)
                    .font(.system(size: 20))
                    .foregroundStyle(.blue)
                    .frame(width: 28)

                // File Info
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(fileName)
                            .font(.system(size: 13, weight: .medium))
                            .lineLimit(1)

                        Text(".\(fileExtension)")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }

                    Text(folderPath)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer()

                // Remove button (on hover)
                if isHovered {
                    Button(action: onRemove) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Remove from recent")
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isHovered ? Color(nsColor: .selectedContentBackgroundColor).opacity(0.5) : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    WelcomeView()
}
