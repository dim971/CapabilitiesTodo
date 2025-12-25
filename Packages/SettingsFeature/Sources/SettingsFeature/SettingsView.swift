//
//  SettingsView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 24/12/2025.
//


import SwiftUI
import Models
import Services

public struct SettingsView: View {
    public let logic: SettingsLogic
    @Environment(\.dismiss) private var dismiss

    public init(logic: SettingsLogic) {
        self.logic = logic
    }

    public var body: some View {
        NavigationStack {
            List {
                Section {
                    Button(action: logic.logout) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .foregroundColor(.red)
                            Text("Déconnexion")
                                .foregroundColor(.red)
                        }
                    }
                }

                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(appVersion)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Paramètres")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    @Previewable @State var root = RootState()

    SettingsView(
        logic: SettingsLogic(
            root: $root,
            env: .mock,
            router: Router()
        )
    )
}
