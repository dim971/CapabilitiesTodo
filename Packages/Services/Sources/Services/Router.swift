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
    public var root: RootRoute = .login

    public init() {}

    public func reset(to root: RootRoute) {
        self.root = root
    }
}
