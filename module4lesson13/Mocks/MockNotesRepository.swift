//
//  MockNotesRepository.swift
//  module4lesson13
//
//  Created by Andrew on 06.12.2026.
//

import Foundation

enum MockRepositoryError : Error {
    case simulatedFailure
}

final class MockNotesRepository: NotesRepository {
    var shouldFail: Bool
    
    init(shouldFail: Bool) {
        self.shouldFail = shouldFail
    }
    
    private var notes: [Note] = [
        Note(id: UUID(), title: "Первая заметка", createdAt: Date(), updatedAt: nil),
        Note(id: UUID(), title: "Вторая заметка", createdAt: Date(), updatedAt: nil),
        Note(id: UUID(), title: "Третья заметка", createdAt: Date(), updatedAt: nil)
    ]
    
    func fetchAll() async throws -> [Note] {
        if shouldFail {
            throw MockRepositoryError.simulatedFailure
        }
        
        try await Task.sleep(for: .milliseconds(300))
        return notes
    }
    
    func save(_ note: Note) async throws {
        if shouldFail {
            throw MockRepositoryError.simulatedFailure
        }
        
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        } else {
            notes.append(note)
        }
    }
   
    func delete(_ ids: [UUID]) async throws {
        if shouldFail {
            throw MockRepositoryError.simulatedFailure
        }
        
        notes.removeAll { note in
            ids.contains(note.id)
        }
    }
    
    func watchNotes() -> AsyncThrowingStream<[Note], any Error> {
        AsyncThrowingStream { continuation in
            if shouldFail {
                continuation.finish(throwing: MockRepositoryError.simulatedFailure)
                return
            }
            
            continuation.yield(notes)
            continuation.finish()
        }
    }
}
