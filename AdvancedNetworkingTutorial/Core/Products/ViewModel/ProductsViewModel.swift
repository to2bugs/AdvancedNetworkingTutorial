//
//  ProductsViewModel.swift
//  AdvancedNetworkingTutorial
//
//  Created by Stephan Dowless on 3/9/26.
//

import Foundation

@Observable
final class ProductsViewModel {
    var products: [Product] = []
	// 依赖注入
	private let service: ProductServiceProtocol
	// 依赖注入: 以便在初始化的时候，可以选择使用哪个服务进行注入
	init(service: ProductServiceProtocol) {
		self.service = service
	}
    
    func loadProducts() async {
		do {
			self.products = try await self.service.fetchProducts()
		} catch {
			print(
				"DEBUG: Failed to fetch products with error: \(error.localizedDescription)"
			)
		}
    }
	
	func createProduct(_ payload: CreateProductRequest) async {
		do {
			let newProduct = try await service.createProduct(payload)
			print("New Product: \(newProduct)")
			products.insert(newProduct, at: 0)
		} catch {
			print(
				"DEBUG: Failed to create product with error: \(error.localizedDescription)"
			)
		}
	}
	
	func updateProduct(_ id: Int, with payload: UpdateProductRequest) async {
		guard let index = products.firstIndex(where: { product in
			product.id == id
		}) else {
			return
		}
		
		do {
			let updatedProduct = try await service.updateProduct(
				id,
				with: payload
			)
			print("Update Product: \(updatedProduct)")
			products[index] = updatedProduct
		} catch {
			print(
				"DEBUG: Failed to update product with error: \(error.localizedDescription)"
			)
		}
	}
	
	func deleteProduct(_ id: Int) async {
		guard let index = products.firstIndex(where: { product in
			product.id == id
		}) else {
			return
		}
		
		do {
			try await service.deleteProduct(id)
			products.remove(at: index)
		} catch {
			print(
				"DEBUG: Failed to delete product with error: \(error.localizedDescription)"
			)
		}
	}
}
