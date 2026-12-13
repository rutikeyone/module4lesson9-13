//
//  AppRouter.swift
//  module4lesson13
//
//  Created by Andrew on 10.12.2026.
//

import Foundation

enum AppRoute: Hashable {
    case noteEditor(noteId: UUID? = nil)
}

@Observable
final class AppRouter {
    var path: [AppRoute] = []
    
    func push(_ route: AppRoute) {
        path.append(route)
    }
    
    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
    
    func popToRoot() {
        path.removeAll()
    }
}

