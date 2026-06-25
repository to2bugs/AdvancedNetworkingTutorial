//
//  UserService.swift
//  AdvancedNetworkingTutorial
//
//  Created by to2bage zero on 2026/6/25.
//

import Foundation

protocol UserServiceProtocol {
	func fetchUsers() async throws -> [User]
	func createUser(_ payload: CreateUserRequest) async throws -> User
	func updateUser(id: Int, payload: UpdateUserRequest) async throws -> User
}

struct UserService: UserServiceProtocol {
	let baseURL: URL = URL(string: "https://api.escuelajs.co/api/v1")!
	
	// 获取
	func fetchUsers() async throws -> [User] {
		let apiRequest = APIRequest<[User]>(method: .get, path: .users(.list))
		return try await execute(apiRequest)
	}
	
	// 创建
	func createUser(_ payload: CreateUserRequest) async throws -> User {
		let apiRequest = try APIRequest<User>(
			method: .post,
			path: .users(.list),
			body: payload
		)
		
		return try await execute(apiRequest)
	}
	
	// 更新
	func updateUser(id: Int, payload: UpdateUserRequest) async throws -> User {
		let apiRequest = try APIRequest<User>(
			method: .put,
			path: .users(.byID(id)),
			body: payload
		)
		
		return try await execute(apiRequest)
	}
	
	///
	
	func execute<Response: Decodable>(_ apiRequest: APIRequest<Response>) async throws -> Response {
		let request = try apiRequest.makeURLRequest(baseURL: baseURL)
		
		let (data, response) = try await URLSession.shared.data(for: request)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard (200...299) ~= httpResponse.statusCode else {
			let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
			print("Create Failed: \(httpResponse.statusCode) - \(bodyString)")
			throw URLError(.badServerResponse)
		}
		
		return try JSONDecoder().decode(Response.self, from: data)
	}
}

struct MockUserService: UserServiceProtocol {
	func fetchUsers() async throws -> [User] {
		return User.mockUsers
	}

	func createUser(_ payload: CreateUserRequest) async throws -> User {
		return User.mockUsers.randomElement()!
	}

	func updateUser(id: Int, payload: UpdateUserRequest) async throws -> User {
		return User.mockUsers.randomElement()!
	}

	
}
