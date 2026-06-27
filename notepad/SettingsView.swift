//
//  SettingsView.swift
//  notepad
//
//  Settings view - simplified
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("fontSize") private var fontSize: Double = 14
    @AppStorage("fontName") private var fontName = "Menlo"
    @AppStorage("wordWrap") private var wordWrap = true
    @AppStorage("showStatusBar") private var showStatusBar = true

    @StateObject private var themeManager = ThemeManager.shared

    private let fonts = ["Menlo", "Monaco", "SF Mono", "Courier New", "Consolas"]

    var body: some View {
        TabView {
            // Editor Tab
            Form {
                Section("Font") {
                    Picker("Font Family", selection: $fontName) {
                        ForEach(fonts, id: \.self) { font in
                            Text(font).tag(font)
                        }
                    }

                    HStack {
                        Text("Size: \(Int(fontSize)) pt")
                        Slider(value: $fontSize, in: 10...48, step: 1)
                    }
                }

                Section("Display") {
                    Toggle("Word Wrap", isOn: $wordWrap)
                    Toggle("Show Status Bar", isOn: $showStatusBar)
                }

                Section("Preview") {
                    Text("The quick brown fox\njumps over the lazy dog")
                        .font(.custom(fontName, size: fontSize))
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(themeManager.currentTheme.backgroundColor))
                        .foregroundStyle(Color(themeManager.currentTheme.foregroundColor))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .formStyle(.grouped)
            .tabItem { Label("Editor", systemImage: "text.cursor") }

            // Theme Tab
            Form {
                Section("Theme") {
                    ForEach(EditorTheme.allThemes) { theme in
                        Button {
                            themeManager.setTheme(theme)
                        } label: {
                            HStack {
                                Circle()
                                    .fill(Color(hex: theme.background))
                                    .frame(width: 20, height: 20)
                                    .overlay(Circle().stroke(Color.secondary, lineWidth: 1))

                                Text(theme.name)

                                Spacer()

                                if themeManager.currentTheme.id == theme.id {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .formStyle(.grouped)
            .tabItem { Label("Theme", systemImage: "paintbrush") }

            // About Tab
            VStack(spacing: 16) {
                Spacer()

                Image(systemName: "doc.text.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.blue)

                Text("Notepad")
                    .font(.title)
                    .fontWeight(.semibold)

                Text("Version 1.0")
                    .foregroundStyle(.secondary)

                Text("A simple, fast text editor for macOS")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Text("© 2026")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 400, height: 350)
    }
}
