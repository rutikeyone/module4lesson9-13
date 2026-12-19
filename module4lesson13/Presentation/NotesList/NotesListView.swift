//
//  NotesListView.swift
//  module4lesson13
//
//  Created by Andrew on 06.12.2026.
//

import SwiftUI
import Dependencies

struct NotesListView: View {
    @State private var viewModel = NotesListViewModel()
    @Environment(AppRouter.self) private var router: AppRouter
    
    var body: some View {
        content
            .navigationTitle(.notesListTitle)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        router.push(.createNote)
                    } label: {
                        Label(.notesListAdd, systemImage: "plus")
                    }
                }
            }
            .task(id: viewModel.attempt) {
                await viewModel.observeNotes()
            }
            .alert(
                .notesListDeleteErrorTitle,
                isPresented: Binding(
                    get: { viewModel.deleteError != nil },
                    set: { if !$0 { viewModel.dismissDeletionError() } }
                ),
                presenting: viewModel.deleteError
            ) { _ in
                
            } message: { error in
                Text(error.localizedDescription)
            }
    }
    
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
            
        case .loaded(let notes):
            if notes.isEmpty {
                ContentUnavailableView(.notesListEmpty, systemImage: "tray")
            } else {
                List {
                    ForEach(notes) { note in
                        NavigationLink(value: AppRoute.editNote(id: note.id)) {
                            Text(note.title)
                        }
                    }
                    .onDelete { indexSet in
                        Task { await viewModel.delete(at: indexSet) }
                    }
                }
            }
        case .failure(let error):
            ContentUnavailableView {
                Label(.notesListLoadErrorTitle, systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.localizedDescription)
            } actions: {
                Button(.commonRetry) {
                    viewModel.retry()
                }
            }
        }
    }
}

#Preview(traits: .navigation) {
    NotesListView()
}

#Preview("Ошибка", traits: .navigation, .dependencies {
    $0.notesRepository = MockNotesRepository(failsOnLoad: true)
}) {
    NotesListView()
}
