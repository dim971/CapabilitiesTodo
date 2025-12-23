//
//  AppEnvironment.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation

struct AppEnvironment: Sendable {
    var api: TodoAPI

    init(api: TodoAPI) {
        self.api = api
    }

    static let live: AppEnvironment = {
        AppEnvironment(api: .live)
    }()

    static let mock: AppEnvironment = {
        AppEnvironment(api: .mock)
    }()
}
