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

public struct RootView: View {
    @State private var rootState = RootState()
    @State private var authState = AuthState()
    @State private var env: AppEnvironment

    public init(env: AppEnvironment) {
        self.env = env
    }

    private var rootLogic: RootLogic {
        RootLogic(state: $rootState, env: env)
    }

    public var body: some View {
        @Bindable var environment = env

        NavigationStack(path: $environment.router.path) {
            rootScreen
                .navigationDestination(for: AppRoute.self) { route in
                    destination(route)
                }
        }
        .task {
            rootLogic.start()
        }
    }

    @ViewBuilder
    private var rootScreen: some View {
        switch env.router.root {
        case .login:
            LoginView(
                state: $authState,
                logic: AuthLogic(
                    state: $authState,
                    root: $rootState,
                    env: env,
                    router: env.router
                )
            )
        case .home:
            TodoView()
                .environment(\.appEnvironment, env)
        default:
            Text("Route racine invalide")
        }
    }

    @ViewBuilder
    private func destination(_ route: AppRoute) -> some View {
        switch route {
        case .addTodo:
            EmptyView()
        case .editTodo(let id):
            Text("Edit todo: \(id)")
        case .login, .home:
            EmptyView()
        }
    }
}

#Preview {
    RootView(env: .mock)
}
