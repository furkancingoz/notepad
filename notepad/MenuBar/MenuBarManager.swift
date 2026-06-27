//
//  MenuBarManager.swift
//  notepad
//
//  Menu bar functionality - simplified
//

import SwiftUI
import AppKit
import Combine

// MARK: - Menu Bar Manager

class MenuBarManager: ObservableObject {
    static let shared = MenuBarManager()

    @Published var quickNoteText: String = ""

    private init() {
        quickNoteText = UserDefaults.standard.string(forKey: "quickNoteText") ?? ""
    }

    func saveQuickNote() {
        UserDefaults.standard.set(quickNoteText, forKey: "quickNoteText")
    }

    func clearQuickNote() {
        quickNoteText = ""
        saveQuickNote()
    }
}

// MARK: - Menu Bar View

struct MenuBarView: View {
    @ObservedObject private var manager = MenuBarManager.shared

    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundStyle(.blue)
                Text("Quick Note")
                    .font(.headline)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 12)

            Divider()

            // Text Editor
            TextEditor(text: $manager.quickNoteText)
                .font(.system(size: 12, design: .monospaced))
                .frame(minHeight: 150)
                .padding(.horizontal, 8)
                .onChange(of: manager.quickNoteText) { _, _ in
                    manager.saveQuickNote()
                }

            Divider()

            // Footer
            HStack {
                Text("\(manager.quickNoteText.count) chars")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Clear") {
                    manager.clearQuickNote()
                }
                .buttonStyle(.plain)
                .font(.caption)
                .disabled(manager.quickNoteText.isEmpty)

                Button("Open App") {
                    NSApp.activate(ignoringOtherApps: true)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            .padding(.horizontal)
            .padding(.bottom, 12)
        }
        .frame(width: 280, height: 280)
    }
}
