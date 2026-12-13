//
//  NoteEditorView.swift
//  module4lesson13
//
//  Created by Andrew on 10.12.2026.
//

import SwiftUI

struct NoteEditorView:  View {
    let noteId: UUID?
    
    init(_ noteId: UUID?) {
        self.noteId = noteId
    }
    
    var body: some View {
        VStack {
            Text("Hello World")
        }
    }
}
