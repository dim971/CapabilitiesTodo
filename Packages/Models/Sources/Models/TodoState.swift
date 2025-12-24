//
//  TodoState.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation

public struct TodoState {
    public var todos: [Todo] = []
    public var newTitle: String = ""
    public var isLoading: Bool = false
    public var errorMessage: String? = nil
    public var togglingId: UUID? = nil

    public init() {}
}
