//
//  Token.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation

public struct Token: Equatable, Sendable {
    public let value: String

    public init(value: String) {
        self.value = value
    }
}
