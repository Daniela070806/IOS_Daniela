//
//  RepoForm.swift
//  GithubClient
//
//  Created by Usuario invitado on 10/7/26.
//



import SwiftUI

struct RepoForm: View {
    @StateObject private var viewController = RepoFormViewController()
    @Binding var selectedTab: Int
    
    var body: some View {
        NavigationStack {
            VStack {
                if viewController.isLoading {
                    ProgressView("Creando Repositorio")
                } else {
                    Spacer()
                    
                    TextField("Name de repostitorio", text: $viewController.repoName)
                        .textFieldStyle(.roundedBorder)
                        .padding(.vertical)
                    
                    TextField("Descripcion de repostitorio", text: $viewController.repoDescription)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(6...10)
                        .padding(.vertical)
                    
                    if let errorMsg = viewController.errorMsg {
                        Spacer()
                        Text(errorMsg)
                            .foregroundStyle(.red)
                            .padding()
                        
                    }
                    Spacer()
                    
                    HStack {
                        Button(action: {
                            print("Boton Aplastado")
                        }) {
                            Label("Cancelar", systemImage: "xmark.circle")
                                .padding(.all, 10)
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.bordered)
                        
                        Button(action: {
                            Task {
                                await viewController.createRepository()
                                if viewController.errorMsg == nil {
                                    selectedTab = 0
                                }
                            }
                        }) {
                            Label("Guardar", systemImage: "square.and.arrow.down")
                                .padding(.all, 10)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .padding()
            .navigationTitle("Formulario de Repositorio")
        }
    }
}

#Preview {
    RepoForm(selectedTab: .constant(1))
}
