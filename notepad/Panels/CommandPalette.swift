//
//  CommandPalette.swift
//  notepad
//
//  Command palette and statistics
//

import SwiftUI

// MARK: - Command Palette

struct CommandPalette: View {
    @Binding var isPresented: Bool
    @State private var search = ""
    @State private var selected = 0

    let commands: [Command]

    var filtered: [Command] {
        search.isEmpty ? commands : commands.filter {
            $0.title.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Type a command...", text: $search)
                    .textFieldStyle(.plain)
                    .onSubmit { execute() }
            }
            .padding(12)

            Divider()

            // List
            ScrollView {
                LazyVStack(spacing: 2) {
                    ForEach(Array(filtered.enumerated()), id: \.element.id) { i, cmd in
                        CommandRow(command: cmd, isSelected: i == selected)
                            .onTapGesture {
                                cmd.action()
                                isPresented = false
                            }
                    }
                }
                .padding(8)
            }
            .frame(maxHeight: 250)

            Divider()

            HStack {
                Text("↑↓ Navigate")
                Text("↵ Execute")
                Text("esc Close")
            }
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .padding(8)
        }
        .frame(width: 400)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 20)
        .onChange(of: search) { _, _ in selected = 0 }
        .onKeyPress(.upArrow) {
            if selected > 0 { selected -= 1 }
            return .handled
        }
        .onKeyPress(.downArrow) {
            if selected < filtered.count - 1 { selected += 1 }
            return .handled
        }
        .onKeyPress(.escape) {
            isPresented = false
            return .handled
        }
    }

    private func execute() {
        guard selected < filtered.count else { return }
        filtered[selected].action()
        isPresented = false
    }
}

struct Command: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let shortcut: String?
    let action: () -> Void
}

struct CommandRow: View {
    let command: Command
    let isSelected: Bool

    var body: some View {
        HStack {
            Image(systemName: command.icon)
                .frame(width: 20)
            Text(command.title)
            Spacer()
            if let shortcut = command.shortcut {
                Text(shortcut)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(isSelected ? Color.accentColor : Color.clear)
        .foregroundStyle(isSelected ? .white : .primary)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - Statistics Panel

struct StatisticsPanel: View {
    let text: String
    @Binding var isPresented: Bool

    var chars: Int { text.count }
    var charsNoSpace: Int { text.filter { !$0.isWhitespace }.count }
    var words: Int { text.split { $0.isWhitespace || $0.isNewline }.count }
    var lines: Int { text.isEmpty ? 0 : text.components(separatedBy: .newlines).count }
    var paragraphs: Int { text.components(separatedBy: "\n\n").filter { !$0.isEmpty }.count }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.doc.horizontal")
                    .foregroundStyle(.blue)
                Text("Statistics")
                    .font(.headline)
                Spacer()
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 12) {
                GridRow {
                    StatItem(label: "Characters", value: chars)
                    StatItem(label: "No Spaces", value: charsNoSpace)
                }
                GridRow {
                    StatItem(label: "Words", value: words)
                    StatItem(label: "Lines", value: lines)
                }
                GridRow {
                    StatItem(label: "Paragraphs", value: paragraphs)
                    StatItem(label: "Reading", value: "\(max(1, words / 200)) min")
                }
            }
        }
        .padding(20)
        .frame(width: 300)
    }
}

struct StatItem: View {
    let label: String
    let value: Any

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(String(describing: value))")
                .font(.title2)
                .fontWeight(.semibold)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Go To Line

struct GoToLinePanel: View {
    @Binding var isPresented: Bool
    let totalLines: Int
    let onGo: (Int) -> Void

    @State private var lineText = ""

    var body: some View {
        VStack(spacing: 16) {
            Text("Go to Line")
                .font(.headline)

            TextField("Line (1-\(totalLines))", text: $lineText)
                .textFieldStyle(.roundedBorder)
                .onSubmit { go() }

            HStack {
                Button("Cancel") { isPresented = false }
                Button("Go") { go() }
                    .buttonStyle(.borderedProminent)
                    .disabled(Int(lineText) == nil)
            }
        }
        .padding(20)
        .frame(width: 220)
    }

    private func go() {
        if let line = Int(lineText), line >= 1, line <= totalLines {
            onGo(line)
            isPresented = false
        }
    }
}
