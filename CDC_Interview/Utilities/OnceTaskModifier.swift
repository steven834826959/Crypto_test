//
//  OnceTaskModifier.swift
//  CDC_Interview
//
//  Created by Steven on 2025/11/13.
//

import SwiftUI

// MARK: only operate once
struct OnlyOnceTaskModifier: ViewModifier {
    // initial is false
    @State private var didAppear = false
    
    // add a closure to receive load action
    private let action: @Sendable () async -> Void
    
    init(action: @escaping @Sendable () async -> Void) {
        self.action = action
    }
    
    func body(content: Content) -> some View {
        content
            .task {
                if !didAppear {
                    await action()
                    didAppear = true
                }
            }
    }
}
extension View {
    func onlyOnceTask(perform action: @escaping @Sendable () async -> Void) -> some View {
        self.modifier(OnlyOnceTaskModifier(action: action))
    }
}
