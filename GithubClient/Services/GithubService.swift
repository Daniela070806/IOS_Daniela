//
//  GithubService.swift
//  GithubClient
//
//  Created by Rod Muñoz on 21/7/26.
//

import Foundation
import Alamofire

class GithubService {
    static let shared = GithubService()
    private let baseUrl = AppConfig.apiBaseURL

    private init() {}

    private var headers: HTTPHeaders {
        [
            .authorization(bearerToken: AppConfig.apiToken),
            .accept("application/vnd.github+json"),
            HTTPHeader(name: "X-GitHub-Api-Version", value: "2022-11-28")
        ]
    }

    // MARK: - GET
    func getRepositories() async throws -> [Repository] {
        let response = await AF.request(
            "\(baseUrl)/user/repos",
            method: .get,
            parameters: [
                "sort": "created",
                "direction": "desc",
                "per_page": 100,
                "affiliation": "owner",
                "t": NSDate().timeIntervalSince1970
            ],
            headers: headers
        )
        .validate(statusCode: 200..<300)
        .serializingDecodable([Repository].self)
        .response

        printResponse(response.data, title: "Respuesta GET")

        switch response.result {
        case .success(let repositories):
            return repositories
        case .failure(let error):
            print(error)
            throw error
        }
    }

    // MARK: - POST
    func createRepository(name: String, description: String) async throws -> Repository {
        let response = await AF.request(
            "\(baseUrl)/user/repos",
            method: .post,
            parameters: [
                "name": name,
                "description": description
            ],
            encoding: JSONEncoding.default,
            headers: headers
        )
        .validate(statusCode: 200..<300)
        .serializingDecodable(Repository.self)
        .response

        printResponse(response.data, title: "Respuesta POST")

        switch response.result {
        case .success(let repository):
            return repository
        case .failure(let error):
            print(error)
            throw error
        }
    }

    // MARK: - PATCH
    func updateRepository(
        owner: String,
        currentName: String,
        newName: String,
        description: String
    ) async throws -> Repository {
        let encodedOwner = pathComponent(owner)
        let encodedCurrentName = pathComponent(currentName)

        let response = await AF.request(
            "\(baseUrl)/repos/\(encodedOwner)/\(encodedCurrentName)",
            method: .patch,
            parameters: [
                "name": newName,
                "description": description
            ],
            encoding: JSONEncoding.default,
            headers: headers
        )
        .validate(statusCode: 200..<300)
        .serializingDecodable(Repository.self)
        .response

        printResponse(response.data, title: "Respuesta PATCH")

        switch response.result {
        case .success(let repository):
            return repository
        case .failure(let error):
            print(error)
            throw error
        }
    }

    // MARK: - DELETE
    func deleteRepository(owner: String, name: String) async throws {
        let encodedOwner = pathComponent(owner)
        let encodedName = pathComponent(name)

        let response = await AF.request(
            "\(baseUrl)/repos/\(encodedOwner)/\(encodedName)",
            method: .delete,
            headers: headers
        )
        .validate(statusCode: 200..<300)
        .serializingData(emptyResponseCodes: [204])
        .response

        printResponse(response.data, title: "Respuesta DELETE")

        switch response.result {
        case .success:
            return
        case .failure(let error):
            print(error)
            throw error
        }
    }

    private func pathComponent(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? value
    }

    private func printResponse(_ data: Data?, title: String) {
        guard let data,
              !data.isEmpty,
              let text = String(data: data, encoding: .utf8) else {
            return
        }

        print("***** \(title) *****")
        print(text)
    }
}
