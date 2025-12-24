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
