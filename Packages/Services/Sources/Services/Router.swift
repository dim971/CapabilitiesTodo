//
//  Router.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
public final class Router {
    public var root: RootRoute = .login
    public var isShowingSettings: Bool = false

    public init() {}

    public func reset(to root: RootRoute) {
        self.root = root
    }

    public func showSettings() {
        isShowingSettings = true
    }

    public func hideSettings() {
        isShowingSettings = false
    }
}

// MARK: - Environment Key

private struct RouterKey: EnvironmentKey {
    @MainActor
    static let defaultValue: Router = Router()
}

public extension EnvironmentValues {
    var router: Router {
        get { self[RouterKey.self] }
        set { self[RouterKey.self] = newValue }
    }
}
