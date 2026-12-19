//
//  RootView.swift
//  module4lesson13
//
//  Created by Andrew on 10.12.2026.
//

import SwiftUI

struct RootView: View {
    @State private var router = AppRouter()
    
    var body: some View {
        NavigationStack(path: $router.path) {
            NotesListView()
                .navigationDestination(for: AppRoute.self) { route in
                    destinationView(for: route)
                }
        }
        .environment(router)
    }
    
    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .createNote: NoteEditorView(noteId: nil)
        case .editNote(let id): NoteEditorView(noteId: id)
        }
    }
}
