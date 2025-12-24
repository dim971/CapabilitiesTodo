//
//  User.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation

public struct User: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var email: String
    public var name: String

    public init(id: UUID, email: String, name: String) {
        self.id = id
        self.email = email
        self.name = name
    }
}
