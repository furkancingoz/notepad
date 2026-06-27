//
//  EditorView.swift
//  notepad
//
//  Simple editor view - minimal version to avoid freezing
//

import SwiftUI
import AppKit

struct EditorView: View {
    @Binding var document: NotepadDocument

    @AppStorage("fontSize") private var fontSize: Double = 14
    @AppStorage("fontName") private var fontName = "Menlo"
    @AppStorage("showStatusBar") private var showStatusBar = true

    @State private var showFindBar = false
    @State private var searchText = ""

    private var lineCount: Int {
        document.text.isEmpty ? 1 : document.text.components(separatedBy: "\n").count
    }

    private var wordCount: Int {
        document.text.split { $0.isWhitespace || $0.isNewline }.count
    }

    private var charCount: Int { document.text.count }

    var body: some View {
        VStack(spacing: 0) {
            // Find Bar
            if showFindBar {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Find", text: $searchText)
                        .textFieldStyle(.plain)
                    Button { showFindBar = false } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.plain)
                }
                .padding(8)
                .background(Color(nsColor: .controlBackgroundColor))
                Divider()
            }

            // Simple Text Editor
            SimpleTextEditor(text: $document.text, fontSize: fontSize, fontName: fontName)

            // Status Bar
            if showStatusBar {
                Divider()
                HStack {
                    Spacer()
                    Text("\(lineCount) lines")
                    Text("•")
                    Text("\(wordCount) words")
                    Text("•")
                    Text("\(charCount) chars")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .toggleFind)) { _ in
            showFindBar = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .increaseFontSize)) { _ in
            fontSize = min(fontSize + 2, 72)
        }
        .onReceive(NotificationCenter.default.publisher(for: .decreaseFontSize)) { _ in
            fontSize = max(fontSize - 2, 8)
        }
        .onReceive(NotificationCenter.default.publisher(for: .resetFontSize)) { _ in
            fontSize = 14
        }
    }
}

// MARK: - Simple NSTextView Wrapper

struct SimpleTextEditor: NSViewRepresentable {
    @Binding var text: String
    var fontSize: Double
    var fontName: String

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder

        let textView = NSTextView()
        textView.isEditable = true
        textView.isSelectable = true
        textView.allowsUndo = true
        textView.isRichText = false
        textView.font = NSFont(name: fontName, size: fontSize) ?? .monospacedSystemFont(ofSize: fontSize, weight: .regular)
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false

        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.containerSize = NSSize(width: scrollView.contentSize.width, height: CGFloat.greatestFiniteMagnitude)
        textView.textContainer?.widthTracksTextView = true

        textView.delegate = context.coordinator
        textView.string = text

        scrollView.documentView = textView
        context.coordinator.textView = textView

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }

        // Only update if not currently editing
        if !context.coordinator.isEditing && textView.string != text {
            let selection = textView.selectedRange()
            textView.string = text
            textView.setSelectedRange(selection)
        }

        // Update font
        textView.font = NSFont(name: fontName, size: fontSize) ?? .monospacedSystemFont(ofSize: fontSize, weight: .regular)
    }

    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: SimpleTextEditor
        weak var textView: NSTextView?
        var isEditing = false

        init(_ parent: SimpleTextEditor) {
            self.parent = parent
        }

        func textDidBeginEditing(_ notification: Notification) {
            isEditing = true
        }

        func textDidEndEditing(_ notification: Notification) {
            isEditing = false
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }
    }
}
