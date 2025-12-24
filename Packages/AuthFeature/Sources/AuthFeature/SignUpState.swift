//
//  SignUpState.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 24/12/2025.
//


import Foundation

struct SignUpState: Equatable {
    var email: String = ""
    var password: String = ""
    var name: String = ""
    var isLoading: Bool = false
    var error: String? = nil

    init() {}
}
