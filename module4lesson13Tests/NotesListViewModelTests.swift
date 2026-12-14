//
//  NotesListViewModelTests.swift
//  module4lesson13Tests
//
//  Created by Andrew on 14.12.2026.
//

import Testing
import Dependencies
@testable import module4lesson13
import Foundation

@Test @MainActor func loadFailureShowsError() async throws {
    let viewModel = withDependencies {
        $0.notesRepository = MockNotesRepository(failsOnLoad: true)
    } operation: {
        NotesListViewModel()
    }
    
    await viewModel.observeNotes()
    
    #expect(viewModel.state == .failure(MockRepositoryError.simulatedFailure))
}

@Test @MainActor func loadingShowsNotes() async throws {
    let viewModel = withDependencies {
        $0.notesRepository = MockNotesRepository()
    } operation: {
        NotesListViewModel()
    }

    let observing = Task { await viewModel.observeNotes() }
    
    for _ in 0..<50 {
        if case .loaded = viewModel.state { break }
        try await Task.sleep(for: .milliseconds(10))
    }
    
    observing.cancel()
    
    #expect(viewModel.state == .loaded(Note.samples))
}

@Test @MainActor func retryFromFailureRestartsLoading() async throws {
    let viewModel = withDependencies {
        $0.notesRepository = MockNotesRepository(failsOnLoad: true)
    } operation: {
        NotesListViewModel()
    }

    await viewModel.observeNotes()
    viewModel.retry()
    
    #expect(viewModel.state == .loading)
    #expect(viewModel.attempt == 1)
}

@Test @MainActor func deletingNoteRemovesItFromState() async throws {
    let viewModel = withDependencies {
        $0.notesRepository = MockNotesRepository()
    } operation: {
        NotesListViewModel()
    }
    
    let observing = Task { await viewModel.observeNotes() }
    try await waitFor {
        if case .loaded = viewModel.state {
            return true
        }
        return false
    }
    
    await viewModel.delete(at: IndexSet(integer: 0))
    
    try await waitFor {
        if case .loaded(let notes) = viewModel.state { return notes.count == Note.samples.count - 1 }
        return false
    }
    
    observing.cancel()
    
    guard case .loaded(let notes) = viewModel.state else { return }
    #expect(notes.map(\.id) == Note.samples.dropFirst().map(\.id))
}

@Test @MainActor func deleteFailureSetsError() async throws {
    let viewModel = withDependencies {
        $0.notesRepository = MockNotesRepository(failsOnDelete: true)
    } operation: {
        NotesListViewModel()
    }

    let observing = Task { await viewModel.observeNotes() }
    try await waitFor {
        if case .loaded = viewModel.state { return true }
        return false
    }
    
    await viewModel.delete(at: IndexSet(integer: 0))
    observing.cancel()
    
    #expect(viewModel.deleteError as? MockRepositoryError == .simulatedFailure)
}

@MainActor
private func waitFor(_ condition: () -> Bool) async throws {
    for _ in 0..<50 {
        if condition() { return }
        try await Task.sleep(for: .milliseconds(10))
    }
    
    Issue.record("Условие не выполнилось за 500 мс")
}
