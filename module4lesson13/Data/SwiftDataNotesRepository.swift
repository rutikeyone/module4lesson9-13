//
//  SwiftDataNotesRepository.swift
//  module4lesson13
//
//  Created by Andrew on 04.12.2026.
//

import Foundation
import SwiftData

final class SwiftDataNotesRepository: NotesRepository {
    private let modelContainer: ModelContainer
    
    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }
    
    func fetchAll() async throws -> [Note] {
        let modelContext = ModelContext(modelContainer)
        
        let descriptor = FetchDescriptor<NoteEntity>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        
        return try modelContext.fetch(descriptor).map { note in
            NoteMapper.toDomain(note)
        }
    }
    
    func fetchNote(_ id: UUID) async throws -> Note? {
        try findNote(id)?.note
    }
    
    func save(_ note: Note) async throws {
        let modelContext = ModelContext(modelContainer)
        let id = note.id
        
        var descriptor = FetchDescriptor<NoteEntity>(
            predicate: #Predicate<NoteEntity> { $0.id == id }
        )
        
        descriptor.fetchLimit = 1
        
        if let entity = try modelContext.fetch(descriptor).first {
            entity.apply(note)
        } else {
            let newNote = NoteMapper.toData(note)
            modelContext.insert(newNote)
        }
        
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
  
    func delete(_ ids: [UUID]) async throws {
        let modelContext = ModelContext(modelContainer)
        
        let descriptor = FetchDescriptor<NoteEntity>(
            predicate: #Predicate<NoteEntity> { ids.contains($0.id) }
        )
        
        for entity in try modelContext.fetch(descriptor) {
            modelContext.delete(entity)
        }
        
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
    
    func watchNotes() -> AsyncThrowingStream<[Note], any Error> {
        return AsyncThrowingStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let producer = Task {
                await self.processRun(into: continuation)
            }
            
            continuation.onTermination = { @Sendable _ in
                producer.cancel()
            }
        }
    }
    
    func watchNote(_ id: UUID) -> AsyncThrowingStream<Note?, any Error> {
        return AsyncThrowingStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let producer = Task  {
                do {
                    let notifications = NotificationCenter.default.notifications(named: ModelContext.didSave)
                    
                    guard let initial = try self.findNote(id) else {
                        continuation.yield(nil)
                        continuation.finish()
                        return
                    }
                    let (note, persistentID) = initial
                    
                    continuation.yield(note)
                    
                    for await notification in notifications {
                        guard isOwnContext(notification.object) else { continue }
                        
                        let info = notification.userInfo ?? [:]
                        let deleted = info[ModelContext.NotificationKey.deletedIdentifiers.rawValue] as? [PersistentIdentifier] ?? []
                        let updated = info[ModelContext.NotificationKey.updatedIdentifiers.rawValue] as? [PersistentIdentifier] ?? []
                        
                        if deleted.contains(persistentID) {
                            continuation.yield(nil)
                            continuation.finish()
                            return
                        }
                        
                        if updated.contains(persistentID) {
                            continuation.yield(try await fetchNote(id))
                        }
                    }
                    
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            
            continuation.onTermination = { @Sendable _ in
                producer.cancel()
            }
        }
    }
    
    private func findNote(_ id: UUID) throws -> (note: Note, persistentID: PersistentIdentifier)? {
        let modelContext = ModelContext(modelContainer)
        
        var descriptor = FetchDescriptor<NoteEntity>(
            predicate: #Predicate<NoteEntity> { $0.id == id }
        )
        
        descriptor.fetchLimit = 1

        guard let entity = try modelContext.fetch(descriptor).first else {
            return nil
        }
        
        return (NoteMapper.toDomain(entity), entity.persistentModelID)
    }
    
    private func processRun(into continuation: AsyncThrowingStream<[Note], any Error>.Continuation) async {
        do {
            let notifications = NotificationCenter.default.notifications(named: ModelContext.didSave)
            continuation.yield(try await fetchAll())
            try await observeSaves(notifications, into: continuation)
            continuation.finish()
        }
        catch is CancellationError {
            continuation.finish()
        }
        catch {
            continuation.finish(throwing: error)
        }
    }
    
    private func observeSaves(
        _ notifications: NotificationCenter.Notifications,
        into continuation: AsyncThrowingStream<[Note], any Error>.Continuation
    ) async throws {
        for await note in notifications {
            try Task.checkCancellation()
            guard isOwnContext(note.object) else { continue }
            continuation.yield(try await self.fetchAll())
        }
    }
    
    private func isOwnContext(_ object: Any?) -> Bool {
        guard let context = object as? ModelContext else { return false }
        return context.container == modelContainer
    }
}
