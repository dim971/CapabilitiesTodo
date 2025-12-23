//
//  Todo.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation

struct Todo: Identifiable, Equatable, Sendable {
    let id: UUID
    var title: String
    var isDone: Bool
}
