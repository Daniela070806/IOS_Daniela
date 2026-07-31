//
//  RepoItem.swift
//  GithubClient
//
//  Created by Usuario invitado on 14/7/26.
//

import SwiftUI

struct RepoItem: View {
    let repository: Repository
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                AsyncImage(url: URL(string: repository.owner.avatarUrl)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Image(uiImage: .imageNotFound)
                        .resizable()
                        .scaledToFit()
                }
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.trailing, 10)

                VStack(alignment: .leading, spacing: 6) {
                    Text(repository.name)
                        .font(.title2)

                    if let description = repository.description,
                       !description.isEmpty {
                        Text(description)
                            .font(.caption)
                    }

                    if let language = repository.language {
                        HStack {
                            Text("Lenguaje:")
                                .font(.caption)
                            Text(language)
                                .font(.caption)
                                .bold()
                        }
                    }
                }
            }

            HStack {
                Button(action: onEdit) {
                    Label("Editar", systemImage: "pencil")
                }
                .buttonStyle(.bordered)

                Spacer()

                Button(role: .destructive, action: onDelete) {
                    Label("Eliminar", systemImage: "trash")
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    RepoItem(
        repository: Repository(
            id: 1,
            name: "GithubClient",
            description: "Cliente GitHub en SwiftUI",
            language: "Swift",
            owner: UserInfo(
                login: "pabloperez",
                name: "Pablo Pérez",
                avatarUrl: "https://cdn-icons-png.flaticon.com/512/9187/9187604.png",
                bio: nil
            )
        ),
        onEdit: {},
        onDelete: {}
    )
}
