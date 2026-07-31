//
//  RepoListViewController.swift
//  GithubClient
//
//  Created by Usuario invitado on 21/7/26.
//

import Foundation

@MainActor
class RepoListViewController: ObservableObject {
    @Published var repositories: [Repository] = []
    @Published var isLoading: Bool = false
    @Published var errorMsg: String?
    @Published var successMsg: String?

    private let githubService: GithubService

    init(service: GithubService = .shared) {
        self.githubService = service
    }

    func loadRepositories() async {
        isLoading = true
        errorMsg = nil

        do {
            repositories = try await githubService.getRepositories()
        } catch {
            errorMsg = error.localizedDescription
        }

        isLoading = false
    }

    func updateRepository(
        repository: Repository,
        newName: String,
        description: String
    ) async -> Bool {
        isLoading = true
        errorMsg = nil
        successMsg = nil

        do {
            let updatedRepository = try await githubService.updateRepository(
                owner: repository.owner.login,
                currentName: repository.name,
                newName: newName,
                description: description
            )

            if let index = repositories.firstIndex(where: { $0.id == repository.id }) {
                repositories[index] = updatedRepository
            }

            successMsg = "Repositorio actualizado correctamente."
            isLoading = false
            return true
        } catch {
            errorMsg = error.localizedDescription
            isLoading = false
            return false
        }
    }

    func deleteRepository(_ repository: Repository) async {
        isLoading = true
        errorMsg = nil
        successMsg = nil

        do {
            try await githubService.deleteRepository(
                owner: repository.owner.login,
                name: repository.name
            )

            repositories.removeAll { $0.id == repository.id }
            successMsg = "Repositorio eliminado correctamente."
        } catch {
            errorMsg = error.localizedDescription
        }

        isLoading = false
    }
}
