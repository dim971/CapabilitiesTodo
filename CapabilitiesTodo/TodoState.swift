//
//  TodoState.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Observation
import Foundation

@Observable
final class TodoState {
    var todos: [Todo] = []
    var newTitle: String = ""
    var isLoading: Bool = false
    var errorMessage: String? = nil
}
