//
//  RootState.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation

public struct RootState {
    public var token: Token?
    public var user: User?

    public init(token: Token? = nil, user: User? = nil) {
        self.token = token
        self.user = user
    }
}
