//
//  Router.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Observation

@MainActor
@Observable
public final class Router {
    public var root: AppRoute = .login
    public var path: [AppRoute] = []

    public init() {}

    public func reset(to root: AppRoute) {
        self.root = root
        self.path = []
    }

    public func push(_ route: AppRoute) {
        path.append(route)
    }

    public func pop() {
        _ = path.popLast()
    }

    public func popToRoot() {
        path.removeAll()
    }
}
