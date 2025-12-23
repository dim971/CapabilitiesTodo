//
//  AppEnvironment.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Observation

@MainActor
@Observable
final class AppEnvironment {
    var api: TodoAPI
    var router: Router

    init(api: TodoAPI, router: Router) {
        self.api = api
        self.router = router
    }

    static var live: AppEnvironment {
        AppEnvironment(api: .live, router: Router())
    }

    static var mock: AppEnvironment {
        AppEnvironment(api: .mock, router: Router())
    }
}
