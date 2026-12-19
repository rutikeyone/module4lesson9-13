//
//  NoteEditorView.swift
//  module4lesson13
//
//  Created by Andrew on 10.12.2026.
//

import SwiftUI
import Dependencies

struct NoteEditorView:  View {
    @State private var viewModel: NoteEditorViewModel
    @Environment(AppRouter.self) private var router: AppRouter
    
    init(noteId: UUID?) {
        self._viewModel = .init(wrappedValue: NoteEditorViewModel(noteId: noteId))
    }
    
    var body: some View {
        content
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.noteEditorSave) {
                        Task { await viewModel.save() }
                    }
                    .disabled(!viewModel.canSave)
                }
            }
            .task(id: viewModel.attempt) {
                await viewModel.observeNote()
            }
            .onChange(of: viewModel.isSaved) { _, isSaved in
                if isSaved { router.pop() }
            }
            .alert(
                .noteEditorSaveErrorTitle,
                isPresented: Binding(
                    get: { viewModel.saveError != nil },
                    set: { if !$0 { viewModel.dismissSaveError() } }
                ),
                presenting: viewModel.saveError
            ) { _ in
                
            } message: { error in
                Text(error.localizedDescription)
            }
    }
    
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .editing:
            Form {
                TextField(.noteEditorTitlePlaceholder, text: $viewModel.title)
            }
        case .deleted:
            ContentUnavailableView(.noteEditorDeleted, systemImage: "trash")
        case .failure(let error):
            ContentUnavailableView {
                Label(.noteEditorLoadErrorTitle, systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.localizedDescription)
            } actions: {
                Button(.commonRetry) { viewModel.retry() }
            }
        }
    }
}

#Preview(traits: .navigation) {
    NoteEditorView(noteId: nil)
}

#Preview("Ошибка сохранения", traits: .navigation, .dependencies {
    $0.notesRepository = MockNotesRepository(failsOnSave: true)
}) {
    NoteEditorView(noteId: nil)
}
