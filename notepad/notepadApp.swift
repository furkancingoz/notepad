//
//  notepadApp.swift
//  notepad
//
//  A simple, fast text editor for macOS
//

import SwiftUI

@main
struct notepadApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Document Editor
        DocumentGroup(newDocument: NotepadDocument()) { file in
            EditorView(document: file.$document)
        }
        .commands {
            CommandGroup(after: .textEditing) {
                Divider()

                Button("Find...") {
                    NotificationCenter.default.post(name: .toggleFind, object: nil)
                }
                .keyboardShortcut("f", modifiers: .command)

                Button("Find & Replace...") {
                    NotificationCenter.default.post(name: .toggleFindReplace, object: nil)
                }
                .keyboardShortcut("f", modifiers: [.command, .option])

                Button("Go to Line...") {
                    NotificationCenter.default.post(name: .showGoToLine, object: nil)
                }
                .keyboardShortcut("g", modifiers: .command)

                Divider()

                Button("Command Palette") {
                    NotificationCenter.default.post(name: .showCommandPalette, object: nil)
                }
                .keyboardShortcut("k", modifiers: .command)

                Button("Statistics") {
                    NotificationCenter.default.post(name: .showStatistics, object: nil)
                }
                .keyboardShortcut("i", modifiers: [.command, .option])
            }

            CommandGroup(after: .toolbar) {
                Toggle("Word Wrap", isOn: Binding(
                    get: { UserDefaults.standard.bool(forKey: "wordWrap") },
                    set: { UserDefaults.standard.set($0, forKey: "wordWrap") }
                ))
                .keyboardShortcut("w", modifiers: [.command, .shift])

                Toggle("Line Numbers", isOn: Binding(
                    get: { UserDefaults.standard.bool(forKey: "showLineNumbers") },
                    set: { UserDefaults.standard.set($0, forKey: "showLineNumbers") }
                ))

                Toggle("Status Bar", isOn: Binding(
                    get: { UserDefaults.standard.bool(forKey: "showStatusBar") },
                    set: { UserDefaults.standard.set($0, forKey: "showStatusBar") }
                ))
            }

            CommandMenu("Format") {
                Button("Increase Font Size") {
                    NotificationCenter.default.post(name: .increaseFontSize, object: nil)
                }
                .keyboardShortcut("+", modifiers: .command)

                Button("Decrease Font Size") {
                    NotificationCenter.default.post(name: .decreaseFontSize, object: nil)
                }
                .keyboardShortcut("-", modifiers: .command)

                Button("Reset Font Size") {
                    NotificationCenter.default.post(name: .resetFontSize, object: nil)
                }
                .keyboardShortcut("0", modifiers: .command)
            }
        }

        // Settings
        Settings {
            SettingsView()
        }
    }
}

// MARK: - App Delegate

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Set defaults
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "wordWrap") == nil {
            defaults.set(true, forKey: "wordWrap")
        }
        if defaults.object(forKey: "showStatusBar") == nil {
            defaults.set(true, forKey: "showStatusBar")
        }
        if defaults.object(forKey: "showLineNumbers") == nil {
            defaults.set(true, forKey: "showLineNumbers")
        }
        if defaults.object(forKey: "fontSize") == nil {
            defaults.set(14.0, forKey: "fontSize")
        }
        if defaults.object(forKey: "fontName") == nil {
            defaults.set("Menlo", forKey: "fontName")
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}
