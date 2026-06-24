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
	private let baseURL: URL = URL(string: "https://api.escuelajs.co/api/v1/products")!
	
	// 新建Product
	func createProduct(_ payload: CreateProductRequest) async throws -> Product {
		var request = URLRequest(url: baseURL)
		request.httpMethod = "POST"
		
		let body = try JSONEncoder().encode(payload)
		request.httpBody = body
		request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		
		let (data, response) = try await URLSession.shared.data(for: request)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200..<300 ~= httpResponse.statusCode else {
			let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
			print("Create Failed: \(httpResponse.statusCode) - \(bodyString)")
			
			throw URLError(.badServerResponse)
		}
		
		return try JSONDecoder().decode(Product.self, from: data)
	}

	
	// 获取Products
	func fetchProducts() async throws -> [Product] {
		let (data, response) = try await URLSession.shared.data(from: baseURL)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200..<300 ~= httpResponse.statusCode else {
			throw URLError(.badServerResponse)
		}
		
		return try JSONDecoder().decode([Product].self, from: data)
	}
	
	// 更新Product
	func updateProduct(_ id: Int, with payload: UpdateProductRequest) async throws -> Product {
		let baseURL: URL = URL(string: "https://api.escuelajs.co/api/v1/products/\(id)")!
		
		var request = URLRequest(url: baseURL)
		request.httpMethod = "PUT"
		
		let body = try JSONEncoder().encode(payload)
		request.httpBody = body
		request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		
		let (data, response) = try await URLSession.shared.data(for: request)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200..<300 ~= httpResponse.statusCode else {
			let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
			print("Update Failed: \(httpResponse.statusCode) - \(bodyString)")
			
			throw URLError(.badServerResponse)
		}
		
		return try JSONDecoder().decode(Product.self, from: data)
	}
	
	// 删除Product
	func deleteProduct(_ id: Int) async throws {
		let baseURL: URL = URL(string: "https://api.escuelajs.co/api/v1/products/\(id)")!
		
		var request = URLRequest(url: baseURL)
		request.httpMethod = "DELETE"
		
		let (data, response) = try await URLSession.shared.data(for: request)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200..<300 ~= httpResponse.statusCode else {
			let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
			print("Create Failed: \(httpResponse.statusCode) - \(bodyString)")
			
			throw URLError(.badServerResponse)
		}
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
