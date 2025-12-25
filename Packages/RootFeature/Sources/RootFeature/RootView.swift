//
//  RootView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import SwiftUI
import Models
import Services
import AuthFeature
import TodoFeature
import SettingsFeature

public struct RootView: View {
    @State private var rootState = RootState()
    @State private var router = Router()

    private let env: AppEnvironment

    public init(env: AppEnvironment) {
        self.env = env
    }

    private var rootLogic: RootLogic {
        RootLogic(
            state: $rootState,
            env: env,
            router: router
        )
    }

    private var settingsLogic: SettingsLogic {
        SettingsLogic(
            root: $rootState,
            env: env,
            router: router
        )
    }

    public var body: some View {
        rootScreen
            .task {
                rootLogic.start()
            }
            .sheet(isPresented: $router.isShowingSettings) {
                SettingsView(logic: settingsLogic)
            }
    }

    @ViewBuilder
    private var rootScreen: some View {
        switch router.root {
        case .login:
            SignInView(root: $rootState)
                .environment(\.appEnvironment, env)
                .environment(\.router, router)
        case .home:
            TodoView()
                .environment(\.appEnvironment, env)
                .environment(\.router, router)
        }
    }
}

#Preview {
    RootView(env: .mock)
}
