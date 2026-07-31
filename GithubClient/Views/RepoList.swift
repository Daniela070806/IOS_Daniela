//
//  RepoList.swift
//  GithubClient
//
//  Created by Usuario invitado on 10/7/26.
//

import SwiftUI

struct RepoList: View {
    @StateObject private var viewController = RepoListViewController()
    @State private var repositoryToEdit: Repository?
    @State private var repositoryToDelete: Repository?

    var body: some View {
        NavigationStack {
            Group {
                if viewController.isLoading && viewController.repositories.isEmpty {
                    ProgressView("Cargando Repositorios...")
                } else if let errorMsg = viewController.errorMsg,
                          viewController.repositories.isEmpty {
                    VStack(spacing: 16) {
                        Text(errorMsg)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)

                        Button("Reintentar") {
                            Task {
                                await viewController.loadRepositories()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                } else {
                    List(viewController.repositories) { repo in
                        RepoItem(
                            repository: repo,
                            onEdit: {
                                repositoryToEdit = repo
                            },
                            onDelete: {
                                repositoryToDelete = repo
                            }
                        )
                    }
                    .refreshable {
                        await viewController.loadRepositories()
                    }
                    .overlay {
                        if viewController.isLoading {
                            ProgressView()
                                .padding()
                                .background(.ultraThinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            .navigationTitle("Repositorios")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            await viewController.loadRepositories()
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewController.isLoading)
                }
            }
        }
        .task {
            if viewController.repositories.isEmpty {
                await viewController.loadRepositories()
            }
        }
        .sheet(item: $repositoryToEdit) { repository in
            RepoEditView(
                repository: repository,
                onSave: { newName, description in
                    await viewController.updateRepository(
                        repository: repository,
                        newName: newName,
                        description: description
                    )
                }
            )
        }
        .confirmationDialog(
            "¿Eliminar repositorio?",
            isPresented: Binding(
                get: { repositoryToDelete != nil },
                set: { if !$0 { repositoryToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Eliminar definitivamente", role: .destructive) {
                guard let repository = repositoryToDelete else { return }
                repositoryToDelete = nil

                Task {
                    await viewController.deleteRepository(repository)
                }
            }

            Button("Cancelar", role: .cancel) {
                repositoryToDelete = nil
            }
        } message: {
            Text("Esta acción elimina el repositorio de GitHub y no se puede deshacer desde la aplicación.")
        }
        .alert(
            "Resultado",
            isPresented: Binding(
                get: {
                    viewController.successMsg != nil ||
                    (viewController.errorMsg != nil && !viewController.repositories.isEmpty)
                },
                set: { newValue in
                    if !newValue {
                        viewController.successMsg = nil
                        viewController.errorMsg = nil
                    }
                }
            )
        ) {
            Button("Aceptar", role: .cancel) {
                viewController.successMsg = nil
                viewController.errorMsg = nil
            }
        } message: {
            Text(viewController.successMsg ?? viewController.errorMsg ?? "")
        }
    }
}

private struct RepoEditView: View {
    let repository: Repository
    let onSave: (_ newName: String, _ description: String) async -> Bool

    @Environment(\.dismiss) private var dismiss
    @State private var repoName: String
    @State private var repoDescription: String
    @State private var isSaving = false

    init(
        repository: Repository,
        onSave: @escaping (_ newName: String, _ description: String) async -> Bool
    ) {
        self.repository = repository
        self.onSave = onSave
        _repoName = State(initialValue: repository.name)
        _repoDescription = State(initialValue: repository.description ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Datos del repositorio") {
                    TextField("Nombre", text: $repoName)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField(
                        "Descripción",
                        text: $repoDescription,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                }
            }
            .navigationTitle("Editar repositorio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .disabled(isSaving)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        Task {
                            isSaving = true
                            let success = await onSave(
                                repoName.trimmingCharacters(in: .whitespacesAndNewlines),
                                repoDescription.trimmingCharacters(in: .whitespacesAndNewlines)
                            )
                            isSaving = false

                            if success {
                                dismiss()
                            }
                        }
                    }
                    .disabled(
                        repoName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                        isSaving
                    )
                }
            }
            .overlay {
                if isSaving {
                    ProgressView("Actualizando...")
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
}

#Preview {
    RepoList()
}
