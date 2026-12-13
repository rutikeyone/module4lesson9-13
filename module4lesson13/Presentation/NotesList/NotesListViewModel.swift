//
//  NotesListViewModel.swift
//  module4lesson13
//
//  Created by Andrew on 06.12.2026.
//

import Foundation
import Dependencies

enum Loadable<Value> {
    case idle
    case loading
    case loaded(Value)
    case failure(Error)
}

extension Loadable: Equatable where Value: Equatable {
    static func == (lhs: Loadable<Value>, rhs: Loadable<Value>) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle): true
        case (.loading, .loading): true
        case let (.loaded(left), .loaded(right)): left == right
        case let (.failure(left), .failure(right)): isSameError(left, right)
        default: false
        }
    }
    
    private static func isSameError(_ lhs: Error, _ rhs: Error) -> Bool {
        let left = lhs as NSError
        let right = rhs as NSError
        
        return left.domain == right.domain && left.code == right.code
    }
}

typealias NotesListState = Loadable<[Note]>

@Observable
@MainActor
final class NotesListViewModel {
    @ObservationIgnored @Dependency(\.notesRepository) private var repository: any NotesRepository
    
    private(set) var state: NotesListState = .idle
    private(set) var deleteError: (any Error)?
    
    private(set) var attempt = 0
    
    func observeNotes() async {
        switch state {
        case .idle, .failure:
            state = .loading
        case .loading, .loaded:
            break
        }
        
        do {
            for try await notes in repository.watchNotes() {
                state = .loaded(notes)
            }
        }
        catch is CancellationError {}
        catch {
            state = .failure(error)
        }
    }
    
    func retry() {
        guard case .failure = state else { return }
        state = .loading
        attempt += 1
    }
    
    func delete(at offsets: IndexSet) {
        guard case .loaded(let notes) = state else { return }
        let targets = offsets.map { notes[$0] }
        
        Task { await deleteNotes(targets) }
    }
    
    func deleteNotes(_ targets: [Note]) async {
        do {
            for note in targets {
                try await repository.delete(note.id)
            }
        }
        catch is CancellationError {}
        catch {
            deleteError = error
        }
    }
    
    func dismissDeletionError() {
        deleteError = nil
    }
}
