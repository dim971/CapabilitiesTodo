//
//  RootLogic.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import SwiftUI
import Models
import Services

public struct RootLogic {
    @Binding public var state: RootState
    public let env: AppEnvironment

    public init(state: Binding<RootState>, env: AppEnvironment) {
        self._state = state
        self.env = env
    }

    public var start: @MainActor () -> Void {
        {
            // Could check for stored token here in the future
            // For now, just start at login
        }
    }
}
