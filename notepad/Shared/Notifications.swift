//
//  Notifications.swift
//  notepad
//
//  Shared notification names used throughout the app
//

import Foundation

extension Notification.Name {
    // Find & Replace
    static let toggleFind = Notification.Name("toggleFind")
    static let toggleFindReplace = Notification.Name("toggleFindReplace")
    static let findNext = Notification.Name("findNext")
    static let findPrevious = Notification.Name("findPrevious")
    static let replaceOne = Notification.Name("replaceOne")

    // Navigation
    static let goToLine = Notification.Name("goToLine")
    static let showGoToLine = Notification.Name("showGoToLine")
    static let showCommandPalette = Notification.Name("showCommandPalette")
    static let showStatistics = Notification.Name("showStatistics")

    // View
    static let wordWrapChanged = Notification.Name("wordWrapChanged")

    // Font
    static let increaseFontSize = Notification.Name("increaseFontSize")
    static let decreaseFontSize = Notification.Name("decreaseFontSize")
    static let resetFontSize = Notification.Name("resetFontSize")

    // Theme
    static let themeChanged = Notification.Name("themeChanged")
}

// MARK: - Replace Info

struct ReplaceInfo {
    let search: String
    let replacement: String
}
