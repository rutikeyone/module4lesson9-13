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
    private(set) var notes: [Note]
    
    let failsOnLoad: Bool
    let failsOnDelete: Bool
    let failsOnSave: Bool
    
    init(
        notes: [Note]? = nil,
        failsOnLoad: Bool = false,
        failsOnDelete: Bool = false,
        failsOnSave: Bool = false
    ) {
        self.notes = notes ?? Note.samples
        
        self.failsOnLoad = failsOnLoad
        self.failsOnDelete = failsOnDelete
        self.failsOnSave = failsOnSave
    }
    
    private var sortedNotes: [Note] {
        notes.sorted { $0.createdAt > $1.createdAt }
    }
    
    private var subscribers: [UUID: ([Note]) -> Void] = [:]
    
    func fetchAll() async throws -> [Note] {
        if failsOnLoad {
            throw MockRepositoryError.simulatedFailure
        }
        
        try await Task.sleep(for: .milliseconds(300))
        return sortedNotes
    }
    
    func save(_ note: Note) async throws {
        if failsOnSave {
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
        if failsOnDelete {
            throw MockRepositoryError.simulatedFailure
        }
        
        notes.removeAll { note in
            ids.contains(note.id)
        }
        
        notifySubscribers()
    }
    
    func watchNotes() -> AsyncThrowingStream<[Note], any Error> {
        let (stream, continuation) = AsyncThrowingStream.makeStream(of: [Note].self)
    
        if failsOnLoad {
            continuation.finish(throwing: MockRepositoryError.simulatedFailure)
            return stream
        }
        
        let id = UUID()
        
        subscribers[id] = { notes in
            continuation.yield(notes)
        }
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.subscribers[id] = nil
            }
        }
        
        continuation.yield(sortedNotes)
        return stream
    }
    
    func watchNote(_ noteId: UUID) -> AsyncThrowingStream<Note?, any Error> {
        let (stream, continuation) = AsyncThrowingStream.makeStream(of: Note?.self)
        
        if failsOnLoad {
            continuation.finish(throwing: MockRepositoryError.simulatedFailure)
            return stream
        }
        
        let id = UUID()
     
        guard let initial = findNote(noteId) else {
            continuation.yield(nil)
            continuation.finish()
            return stream
        }
        
        continuation.yield(initial)
        
        var lastNote = initial
        
        subscribers[id] = { [weak self] _ in
            guard let self else { return }
            
            let note = findNote(noteId)
            
            guard note != lastNote else { return }
            
            if let note {
                lastNote = note
                continuation.yield(note)
            } else {
                continuation.yield(nil)
                continuation.finish()
            }
        }
        
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.subscribers[id] = nil
            }
        }
        
        return stream
    }
    
    func fetchNote(_ id: UUID) throws -> Note? {
        if failsOnLoad {
            throw MockRepositoryError.simulatedFailure
        }
        
        return findNote(id)
    }
    
    private func findNote(_ id: UUID) -> Note? {
        notes.first(where: { $0.id == id })
    }
    
    private func notifySubscribers() {
        for notify in subscribers.values {
            notify(sortedNotes)
        }
    }
}
