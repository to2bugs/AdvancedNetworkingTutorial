//
//  ProductService.swift
//  AdvancedNetworkingTutorial
//
//  Created by to2bage zero on 2026/6/23.
//

import Foundation

protocol ProductServiceProtocol {
	func fetchProducts() async throws -> [Product]
	func createProduct(_ payload: CreateProductRequest) async throws -> Product
	func updateProduct(_ id: Int, with payload: UpdateProductRequest) async throws -> Product
	func deleteProduct(_ id: Int) async throws
}

// 生产用的Service
struct ProductService: ProductServiceProtocol {
	private let baseURL: URL = URL(string: "https://api.escuelajs.co/api/v1/")!
	
	// 新建Product
	func createProduct(_ payload: CreateProductRequest) async throws -> Product {
		
		let apiRequest = try APIRequest<Product>(
			method: .post,
			path: APIRoute.products(.list),
			body: payload
		)
		
		return try await execute(apiRequest)
	}

	
	// 获取Products
	func fetchProducts() async throws -> [Product] {
		let apiRequest = APIRequest<[Product]>(
			method: .get,
			path: APIRoute.products(.list)
		)
		return try await execute(apiRequest)
	}
	
	// 更新Product
	func updateProduct(_ id: Int, with payload: UpdateProductRequest) async throws -> Product {

		let apiRequest = try APIRequest<Product>(
			method: .put,
			path: APIRoute.products(.byID(id)),
			queryItems: [],
			headers: ["Content-Type": "application/json"],
			body: payload
		)
		
		return try await execute(apiRequest)
	}
	
	// 删除Product "https://api.escuelajs.co/api/v1/products/\(id)"
	func deleteProduct(_ id: Int) async throws {
		
		let apiRequest = APIRequest<EmptyResponse>(
			method: .delete,
			path: APIRoute.products(.byID(id))
		)
		let _ = try await execute(apiRequest)
	}
	
	///
	private func execute<Response: Decodable>(_ apiRequest: APIRequest<Response>) async throws -> Response {
		let request = try apiRequest.makeURLRequest(baseURL: baseURL)
		
		let (data, response) = try await URLSession.shared.data(for: request)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200..<300 ~= httpResponse.statusCode else {
			let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
			print("Create Failed: \(httpResponse.statusCode) - \(bodyString)")
			
			throw URLError(.badServerResponse)
		}
		
		return try JSONDecoder().decode(Response.self, from: data)
	}
}

// 测试用的Service
struct MockProductService: ProductServiceProtocol {
	func createProduct(_ payloads: CreateProductRequest) async throws -> Product {
		return Product.mockProducts.first!
	}

	func fetchProducts() async throws -> [Product] {
		return Product.mockProducts
	}
	
	func updateProduct(_ id: Int, with payload: UpdateProductRequest) async throws -> Product {
		return Product.mockProducts.first!
	}
	
	func deleteProduct(_ id: Int) async throws {
		
	}
}
