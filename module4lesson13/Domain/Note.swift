//
//  Note.swift
//  module4lesson13
//
//  Created by Andrew on 04.12.2026.
//

import Foundation

struct Note: Identifiable, Equatable, Sendable {
    let id: UUID
    let title: String
    let createdAt: Date
    let updatedAt: Date?
}
