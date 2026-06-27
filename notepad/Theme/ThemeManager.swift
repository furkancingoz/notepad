//
//  ThemeManager.swift
//  notepad
//
//  Theme management - simplified
//

import SwiftUI
import AppKit
import Combine

// MARK: - Theme Model

struct EditorTheme: Identifiable, Equatable {
    let id: String
    let name: String
    let isDark: Bool
    let background: String
    let foreground: String
    let selection: String
    let cursor: String
    let accent: String

    var backgroundColor: NSColor { NSColor(hex: background) }
    var foregroundColor: NSColor { NSColor(hex: foreground) }
    var selectionColor: NSColor { NSColor(hex: selection) }
    var cursorColor: NSColor { NSColor(hex: cursor) }
    var accentColor: NSColor { NSColor(hex: accent) }
}

// MARK: - Built-in Themes

extension EditorTheme {
    static let defaultLight = EditorTheme(
        id: "default-light", name: "Default Light", isDark: false,
        background: "#FFFFFF", foreground: "#1D1D1F",
        selection: "#B4D8FD", cursor: "#1D1D1F", accent: "#007AFF"
    )

    static let defaultDark = EditorTheme(
        id: "default-dark", name: "Default Dark", isDark: true,
        background: "#1E1E1E", foreground: "#D4D4D4",
        selection: "#264F78", cursor: "#FFFFFF", accent: "#0A84FF"
    )

    static let dracula = EditorTheme(
        id: "dracula", name: "Dracula", isDark: true,
        background: "#282A36", foreground: "#F8F8F2",
        selection: "#44475A", cursor: "#F8F8F2", accent: "#BD93F9"
    )

    static let nord = EditorTheme(
        id: "nord", name: "Nord", isDark: true,
        background: "#2E3440", foreground: "#D8DEE9",
        selection: "#434C5E", cursor: "#D8DEE9", accent: "#88C0D0"
    )

    static let monokai = EditorTheme(
        id: "monokai", name: "Monokai", isDark: true,
        background: "#272822", foreground: "#F8F8F2",
        selection: "#49483E", cursor: "#F8F8F2", accent: "#F92672"
    )

    static let solarizedLight = EditorTheme(
        id: "solarized-light", name: "Solarized Light", isDark: false,
        background: "#FDF6E3", foreground: "#657B83",
        selection: "#EEE8D5", cursor: "#657B83", accent: "#268BD2"
    )

    static let solarizedDark = EditorTheme(
        id: "solarized-dark", name: "Solarized Dark", isDark: true,
        background: "#002B36", foreground: "#839496",
        selection: "#073642", cursor: "#839496", accent: "#268BD2"
    )

    static let allThemes: [EditorTheme] = [
        .defaultLight, .defaultDark, .solarizedLight, .solarizedDark,
        .dracula, .nord, .monokai
    ]

    static let lightThemes: [EditorTheme] = allThemes.filter { !$0.isDark }
    static let darkThemes: [EditorTheme] = allThemes.filter { $0.isDark }
}

// MARK: - Theme Manager

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var currentTheme: EditorTheme
    @Published var followSystemAppearance: Bool

    private init() {
        let defaults = UserDefaults.standard
        self.followSystemAppearance = defaults.bool(forKey: "followSystemAppearance")

        if let savedId = defaults.string(forKey: "selectedThemeId"),
           let theme = EditorTheme.allThemes.first(where: { $0.id == savedId }) {
            self.currentTheme = theme
        } else {
            // Default to light theme - system appearance check happens later
            self.currentTheme = .defaultLight
        }

        // Defer system appearance check until app is ready
        DispatchQueue.main.async { [weak self] in
            self?.checkSystemAppearance()
        }
    }

    private func checkSystemAppearance() {
        guard followSystemAppearance else { return }
        guard UserDefaults.standard.string(forKey: "selectedThemeId") == nil else { return }

        if let appearance = NSApp?.effectiveAppearance {
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            currentTheme = isDark ? .defaultDark : .defaultLight
        }
    }

    func setTheme(_ theme: EditorTheme) {
        currentTheme = theme
        UserDefaults.standard.set(theme.id, forKey: "selectedThemeId")
    }

    func updateForSystemAppearance() {
        guard followSystemAppearance else { return }
        if let appearance = NSApp?.effectiveAppearance {
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            currentTheme = isDark ? .defaultDark : .defaultLight
        }
    }
}

// MARK: - NSColor Hex Extension

extension NSColor {
    convenience init(hex: String) {
        var hex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hex = hex.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)

        self.init(
            red: CGFloat((rgb & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgb & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgb & 0x0000FF) / 255.0,
            alpha: 1.0
        )
    }
}

extension Color {
    init(hex: String) {
        self.init(nsColor: NSColor(hex: hex))
    }
}
