//
//  SignInState.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation

public struct SignInState: Equatable {
    public var email: String = ""
    public var password: String = ""
    public var isLoading: Bool = false
    public var error: String? = nil

    public init() {}
}
