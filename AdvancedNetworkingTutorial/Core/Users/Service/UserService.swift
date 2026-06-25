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
	var apiClient: APIClient
	
	init() {
		self.apiClient = APIClient(baseURL: URLConstants.baseURL)
	}
	
	// 获取
	func fetchUsers() async throws -> [User] {
		let apiRequest = APIRequest<[User]>(method: .get, path: .users(.list))
		return try await self.apiClient.execute(apiRequest)
	}
	
	// 创建
	func createUser(_ payload: CreateUserRequest) async throws -> User {
		let apiRequest = try APIRequest<User>(
			method: .post,
			path: .users(.list),
			body: payload
		)
		
		return try await self.apiClient.execute(apiRequest)
	}
	
	// 更新
	func updateUser(id: Int, payload: UpdateUserRequest) async throws -> User {
		let apiRequest = try APIRequest<User>(
			method: .put,
			path: .users(.byID(id)),
			body: payload
		)
		
		return try await self.apiClient.execute(apiRequest)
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
