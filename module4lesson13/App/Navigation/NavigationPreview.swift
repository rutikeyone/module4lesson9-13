//
//  NavigationPreiew.swift
//  module4lesson13
//
//  Created by Andrew on 10.12.2026.
//

import SwiftUI

struct NavigationPreview: PreviewModifier {
    func body(content: Content, context: Void) -> some View {
        NavigationStack {
            content
        }
        .environment(AppRouter())
    }
}

extension PreviewTrait where T == Preview.ViewTraits {
    @MainActor static var navigation: Self {
        .modifier(NavigationPreview())
    }
}
