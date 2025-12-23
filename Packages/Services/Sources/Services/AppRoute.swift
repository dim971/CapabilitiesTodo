//
//  AppRoute.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation

public enum AppRoute: Hashable {
    case addTodo
    case editTodo(id: UUID)
}
