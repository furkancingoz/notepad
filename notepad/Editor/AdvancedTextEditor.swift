//
//  AdvancedTextEditor.swift
//  notepad
//
//  NSTextView with line numbers
//

import SwiftUI
import AppKit

struct AdvancedTextEditor: NSViewRepresentable {
    @Binding var text: String
    var font: NSFont
    var theme: EditorTheme
    var showLineNumbers: Bool
    var wordWrap: Bool
    var highlightCurrentLine: Bool
    var searchText: String

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = !wordWrap
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = true
        scrollView.backgroundColor = theme.backgroundColor

        let textView = LineNumberTextView()
        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = !wordWrap
        textView.autoresizingMask = wordWrap ? [.width] : []

        textView.textContainer?.containerSize = NSSize(
            width: wordWrap ? scrollView.contentSize.width : CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )
        textView.textContainer?.widthTracksTextView = wordWrap

        textView.isEditable = true
        textView.isSelectable = true
        textView.allowsUndo = true
        textView.isRichText = false
        textView.font = font
        textView.backgroundColor = theme.backgroundColor
        textView.textColor = theme.foregroundColor
        textView.insertionPointColor = theme.cursorColor

        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isContinuousSpellCheckingEnabled = false

        textView.delegate = context.coordinator
        textView.string = text

        scrollView.documentView = textView

        // Setup line number ruler
        if showLineNumbers {
            let rulerView = LineNumberRulerView(textView: textView)
            rulerView.theme = theme
            scrollView.verticalRulerView = rulerView
            scrollView.hasVerticalRuler = true
            scrollView.rulersVisible = true
        }

        context.coordinator.textView = textView
        context.coordinator.scrollView = scrollView
        context.coordinator.setupNotifications()

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }

        // Prevent recursive updates
        if context.coordinator.isUpdating { return }

        // Update text only if changed externally
        if textView.string != text && !context.coordinator.internalChange {
            textView.string = text
        }
        context.coordinator.internalChange = false

        // Update appearance
        textView.font = font
        textView.backgroundColor = theme.backgroundColor
        textView.textColor = theme.foregroundColor
        textView.insertionPointColor = theme.cursorColor
        scrollView.backgroundColor = theme.backgroundColor

        // Update ruler
        if let ruler = scrollView.verticalRulerView as? LineNumberRulerView {
            ruler.theme = theme
            ruler.needsDisplay = true
        }

        // Update line numbers visibility
        scrollView.hasVerticalRuler = showLineNumbers
        scrollView.rulersVisible = showLineNumbers
    }

    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: AdvancedTextEditor
        weak var textView: NSTextView?
        weak var scrollView: NSScrollView?
        var isUpdating = false
        var internalChange = false
        private var observers: [NSObjectProtocol] = []

        init(_ parent: AdvancedTextEditor) {
            self.parent = parent
        }

        deinit {
            observers.forEach { NotificationCenter.default.removeObserver($0) }
        }

        func setupNotifications() {
            observers.append(NotificationCenter.default.addObserver(
                forName: .findNext, object: nil, queue: .main
            ) { [weak self] n in
                if let s = n.object as? String { self?.findNext(s) }
            })

            observers.append(NotificationCenter.default.addObserver(
                forName: .findPrevious, object: nil, queue: .main
            ) { [weak self] n in
                if let s = n.object as? String { self?.findPrevious(s) }
            })

            observers.append(NotificationCenter.default.addObserver(
                forName: .goToLine, object: nil, queue: .main
            ) { [weak self] n in
                if let line = n.object as? Int { self?.goToLine(line) }
            })

            observers.append(NotificationCenter.default.addObserver(
                forName: .replaceOne, object: nil, queue: .main
            ) { [weak self] n in
                if let info = n.object as? ReplaceInfo { self?.replaceOne(info) }
            })
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            internalChange = true
            parent.text = textView.string

            // Update line numbers
            if let ruler = scrollView?.verticalRulerView as? LineNumberRulerView {
                ruler.needsDisplay = true
            }
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            if let ruler = scrollView?.verticalRulerView as? LineNumberRulerView {
                ruler.needsDisplay = true
            }
        }

        func findNext(_ searchText: String) {
            guard let tv = textView, !searchText.isEmpty else { return }
            let text = tv.string as NSString
            let start = tv.selectedRange().upperBound
            var range = NSRange(location: start, length: text.length - start)
            var found = text.range(of: searchText, options: .caseInsensitive, range: range)
            if found.location == NSNotFound {
                range = NSRange(location: 0, length: start)
                found = text.range(of: searchText, options: .caseInsensitive, range: range)
            }
            if found.location != NSNotFound {
                tv.setSelectedRange(found)
                tv.scrollRangeToVisible(found)
            }
        }

        func findPrevious(_ searchText: String) {
            guard let tv = textView, !searchText.isEmpty else { return }
            let text = tv.string as NSString
            let start = tv.selectedRange().location
            var range = NSRange(location: 0, length: start)
            var found = text.range(of: searchText, options: [.caseInsensitive, .backwards], range: range)
            if found.location == NSNotFound {
                range = NSRange(location: start, length: text.length - start)
                found = text.range(of: searchText, options: [.caseInsensitive, .backwards], range: range)
            }
            if found.location != NSNotFound {
                tv.setSelectedRange(found)
                tv.scrollRangeToVisible(found)
            }
        }

        func goToLine(_ lineNumber: Int) {
            guard let tv = textView else { return }
            let text = tv.string as NSString
            var line = 1, pos = 0
            for i in 0..<text.length {
                if line == lineNumber { pos = i; break }
                if text.character(at: i) == 10 { line += 1 }
            }
            tv.setSelectedRange(NSRange(location: pos, length: 0))
            tv.scrollRangeToVisible(NSRange(location: pos, length: 0))
        }

        func replaceOne(_ info: ReplaceInfo) {
            guard let tv = textView else { return }
            let sel = tv.selectedRange()
            let selected = (tv.string as NSString).substring(with: sel)
            if selected.lowercased() == info.search.lowercased() {
                tv.replaceCharacters(in: sel, with: info.replacement)
            }
            findNext(info.search)
        }
    }
}

// MARK: - Line Number Text View

class LineNumberTextView: NSTextView {
    override func insertTab(_ sender: Any?) {
        insertText("\t", replacementRange: selectedRange())
    }
}

// MARK: - Line Number Ruler View

class LineNumberRulerView: NSRulerView {
    var theme: EditorTheme?
    private weak var textView: NSTextView?

    init(textView: NSTextView) {
        self.textView = textView
        super.init(scrollView: textView.enclosingScrollView, orientation: .verticalRuler)
        self.clientView = textView
        self.ruleThickness = 40

        NotificationCenter.default.addObserver(
            self, selector: #selector(textChanged),
            name: NSText.didChangeNotification, object: textView
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(textChanged),
            name: NSTextView.didChangeSelectionNotification, object: textView
        )
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func textChanged(_ notification: Notification) {
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let theme = theme else {
            NSColor.windowBackgroundColor.setFill()
            dirtyRect.fill()
            return
        }

        // Background
        theme.backgroundColor.blended(withFraction: 0.05, of: .gray)?.setFill()
        dirtyRect.fill()

        guard let textView = textView,
              let layoutManager = textView.layoutManager,
              let container = textView.textContainer else { return }

        let visibleRect = scrollView?.contentView.bounds ?? bounds
        let textInset = textView.textContainerInset

        // Get visible range
        let glyphRange = layoutManager.glyphRange(forBoundingRect: visibleRect, in: container)
        let charRange = layoutManager.characterRange(forGlyphRange: glyphRange, actualGlyphRange: nil)

        let content = textView.string as NSString

        // Count lines before visible area
        var lineNum = 1
        for i in 0..<charRange.location {
            if content.character(at: i) == 10 { lineNum += 1 }
        }

        // Current line
        let selLoc = textView.selectedRange().location
        var currentLine = 1
        for i in 0..<min(selLoc, content.length) {
            if content.character(at: i) == 10 { currentLine += 1 }
        }

        // Draw line numbers
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular),
            .foregroundColor: theme.foregroundColor.withAlphaComponent(0.5)
        ]
        let currentAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .medium),
            .foregroundColor: theme.foregroundColor
        ]

        var index = charRange.location
        while index <= NSMaxRange(charRange) {
            let lineRange = content.lineRange(for: NSRange(location: index, length: 0))
            let glyphRange = layoutManager.glyphRange(forCharacterRange: lineRange, actualCharacterRange: nil)
            var rect = layoutManager.boundingRect(forGlyphRange: glyphRange, in: container)
            rect.origin.y += textInset.height

            // Highlight current line
            if lineNum == currentLine {
                theme.accentColor.withAlphaComponent(0.1).setFill()
                NSRect(x: 0, y: rect.origin.y, width: ruleThickness, height: rect.height).fill()
            }

            let str = "\(lineNum)"
            let size = str.size(withAttributes: attrs)
            let point = NSPoint(
                x: ruleThickness - size.width - 6,
                y: rect.origin.y + (rect.height - size.height) / 2
            )
            str.draw(at: point, withAttributes: lineNum == currentLine ? currentAttrs : attrs)

            lineNum += 1
            index = NSMaxRange(lineRange)
            if lineRange.length == 0 { break }
        }
    }
}
