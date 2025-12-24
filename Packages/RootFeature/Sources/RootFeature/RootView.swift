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
    @State private var signInState = SignInState()
    @State private var env: AppEnvironment

    public init(env: AppEnvironment) {
        self.env = env
    }

    private var rootLogic: RootLogic {
        RootLogic(state: $rootState, env: env)
    }

    private var settingsLogic: SettingsLogic {
        SettingsLogic(root: $rootState, env: env)
    }

    public var body: some View {
        @Bindable var environment = env

        rootScreen
            .task {
                rootLogic.start()
            }
            .sheet(isPresented: $environment.router.isShowingSettings) {
                SettingsView(logic: settingsLogic)
            }
    }

    @ViewBuilder
    private var rootScreen: some View {
        switch env.router.root {
        case .login:
            SignInView(
                state: $signInState,
                root: $rootState,
                logic: SignInLogic(
                    state: $signInState,
                    root: $rootState,
                    env: env
                )
            )
            .environment(\.appEnvironment, env)
        case .home:
            TodoView()
                .environment(\.appEnvironment, env)
        }
    }
}

#Preview {
    RootView(env: .mock)
}
