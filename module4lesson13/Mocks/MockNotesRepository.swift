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
    
    private var sortedNotes: [Note] {
        notes.sorted { $0.createdAt > $1.createdAt }
    }
    
    private var continuations: [UUID: AsyncThrowingStream<[Note], Error>.Continuation] = [:]
    
    func fetchAll() async throws -> [Note] {
        if shouldFail {
            throw MockRepositoryError.simulatedFailure
        }
        
        try await Task.sleep(for: .milliseconds(300))
        return sortedNotes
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
        
        notifySubscribers()
    }
   
    func delete(_ ids: [UUID]) async throws {
        if shouldFail {
            throw MockRepositoryError.simulatedFailure
        }
        
        notes.removeAll { note in
            ids.contains(note.id)
        }
        
        notifySubscribers()
    }
    
    func watchNotes() -> AsyncThrowingStream<[Note], any Error> {
        let (stream, continuation) = AsyncThrowingStream.makeStream(of: [Note].self)
    
        if shouldFail {
            continuation.finish(throwing: MockRepositoryError.simulatedFailure)
            return stream
        }
        
        let id = UUID()
        
        continuations[id] = continuation
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.continuations[id] = nil
            }
        }
        
        continuation.yield(sortedNotes)
        return stream
    }
    
    private func notifySubscribers() {
        for continuation in continuations.values {
            continuation.yield(sortedNotes)
        }
    }
}
