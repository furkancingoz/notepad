//
//  NotepadDocument.swift
//  notepad
//
//  Plain text document model for Notepad
//

import SwiftUI
import UniformTypeIdentifiers

struct NotepadDocument: FileDocument {
    var text: String

    static var readableContentTypes: [UTType] { [.plainText, .utf8PlainText] }
    static var writableContentTypes: [UTType] { [.plainText] }

    init(text: String = "") {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        if let data = configuration.file.regularFileContents {
            // Try UTF-8 first, then other encodings
            if let string = String(data: data, encoding: .utf8) {
                text = string
            } else if let string = String(data: data, encoding: .utf16) {
                text = string
            } else if let string = String(data: data, encoding: .ascii) {
                text = string
            } else {
                throw CocoaError(.fileReadCorruptFile)
            }
        } else {
            text = ""
        }
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = text.data(using: .utf8) ?? Data()
        return FileWrapper(regularFileWithContents: data)
    }
}
