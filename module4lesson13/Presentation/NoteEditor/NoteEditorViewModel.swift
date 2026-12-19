//
//  NoteEditorViewModel.swift
//  module4lesson13
//
//  Created by Andrew on 18.12.2026.
//

import Foundation
import Dependencies

enum NoteEditorState {
    case loading
    case editing
    case deleted
    case failure(any Error)
}

@Observable
final class NoteEditorViewModel {
    @ObservationIgnored @Dependency(\.notesRepository) private var repository: NotesRepository
    @ObservationIgnored @Dependency(\.uuid) private var uuid: UUIDGenerator
    @ObservationIgnored @Dependency(\.date.now) private var now: Date
    
    private let noteId: UUID?
    private var original: Note?
    
    var title: String = ""
    private(set) var state: NoteEditorState
    
    private(set) var isSaving: Bool = false
    private(set) var isSaved: Bool = false
    private(set) var saveError: (any Error)?
    
    private(set) var attempt: Int = 0
    
    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    var canSave: Bool {
        guard case .editing = state else { return false }
        return !trimmedTitle.isEmpty && !isSaving && trimmedTitle != original?.title
    }
    
    init(noteId: UUID?) {
        self.noteId = noteId
        
        state = noteId == nil ? .editing : .loading
    }
    
    func observeNote() async {
        guard let noteId else { return }
        
        do {
            for try await note in repository.watchNote(noteId) {
                guard let note else {
                    state = .deleted
                    return
                }
                
                if original == nil {
                    title = note.title
                }
                
                original = note
                state = .editing
            }
        }
        catch is CancellationError {}
        catch {
            state = .failure(error)
        }
    }
    
    func save() async {
        guard canSave else { return }
        
        isSaving = true
        defer { isSaving = false }
        
        let note = Note(
            id: original?.id ?? uuid(),
            title: trimmedTitle,
            createdAt: original?.createdAt ?? now,
            updatedAt: original == nil ? nil : now
        )
        
        do {
            try await repository.save(note)
            original = note
            
            isSaved = true
        } catch {
            saveError = error
        }
    }
    
    func retry() {
        guard case .failure = state else { return }
        state = .loading
        attempt += 1
    }
    
    func dismissSaveError() {
        saveError = nil
    }
}
