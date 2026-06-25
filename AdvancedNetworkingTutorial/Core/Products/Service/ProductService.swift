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
	
	private var apiClient: APIClient
	
	init() {
		self.apiClient = APIClient(baseURL: URLConstants.baseURL)
	}
	
	// 新建Product
	func createProduct(_ payload: CreateProductRequest) async throws -> Product {
		
		let apiRequest = try APIRequest<Product>(
			method: .post,
			path: APIRoute.products(.list),
			body: payload
		)
		
		return try await self.apiClient.execute(apiRequest)
	}

	
	// 获取Products
	func fetchProducts() async throws -> [Product] {
		let apiRequest = APIRequest<[Product]>(
			method: .get,
			path: APIRoute.products(.list)
		)
		return try await self.apiClient.execute(apiRequest)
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
		
		return try await self.apiClient.execute(apiRequest)
	}
	
	// 删除Product "https://api.escuelajs.co/api/v1/products/\(id)"
	func deleteProduct(_ id: Int) async throws {
		
		let apiRequest = APIRequest<EmptyResponse>(
			method: .delete,
			path: APIRoute.products(.byID(id))
		)
		let _ = try await self.apiClient.execute(apiRequest)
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
