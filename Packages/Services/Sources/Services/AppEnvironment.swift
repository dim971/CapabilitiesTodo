//
//  AppEnvironment.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
public final class AppEnvironment {
    public var api: TodoAPI
    public var router: Router

    public init(api: TodoAPI, router: Router) {
        self.api = api
        self.router = router
    }

    public static var live: AppEnvironment {
        AppEnvironment(api: .live, router: Router())
    }

    public static var mock: AppEnvironment {
        AppEnvironment(api: .mock, router: Router())
    }
}

// MARK: - Environment Key

private struct AppEnvironmentKey: EnvironmentKey {
    @MainActor
    static let defaultValue: AppEnvironment = .mock
}

public extension EnvironmentValues {
    var appEnvironment: AppEnvironment {
        get { self[AppEnvironmentKey.self] }
        set { self[AppEnvironmentKey.self] = newValue }
    }
}
