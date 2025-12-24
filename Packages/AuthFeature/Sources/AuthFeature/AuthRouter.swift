//
//  AuthRouter.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 24/12/2025.
//


import Foundation
import Observation

@MainActor
@Observable
final class AuthRouter {
    var path: [AuthRoute] = []

    init() {}

    func push(_ route: AuthRoute) {
        path.append(route)
    }

    func pop() {
        _ = path.popLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}
