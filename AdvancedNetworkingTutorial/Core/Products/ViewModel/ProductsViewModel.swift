//
//  ProductsViewModel.swift
//  AdvancedNetworkingTutorial
//
//  Created by Stephan Dowless on 3/9/26.
//

import Foundation

@Observable @MainActor
final class ProductsViewModel {
	var loadingState: LoadingState<[Product]> = .idle
	
	// 依赖注入
	private let service: ProductServiceProtocol
	// 依赖注入: 以便在初始化的时候，可以选择使用哪个服务进行注入
	init(service: ProductServiceProtocol) {
		self.service = service
	}
    
    func loadProducts() async {
		loadingState = .loading
		do {
			let products = try await self.service.fetchProducts()
			self.loadingState = products.isEmpty ? LoadingState.empty :
				.loaded(products)
		} catch {
			loadingState = .error(error.localizedDescription)
			print(
				"DEBUG: Failed to fetch products with error: \(error.localizedDescription)"
			)
		}
    }
	
	func createProduct(_ payload: CreateProductRequest) async {
		do {
			let newProduct = try await service.createProduct(payload)
			insertOrStartProducts(with: newProduct)
		} catch {
			print(
				"DEBUG: Failed to create product with error: \(error.localizedDescription)"
			)
		}
	}
	
	func updateProduct(_ id: Int, with payload: UpdateProductRequest) async {
		do {
			let updatedProduct = try await service.updateProduct(
				id,
				with: payload
			)
			
			replaceProductIfLoaded(with: updatedProduct)
		} catch {
			print(
				"DEBUG: Failed to update product with error: \(error.localizedDescription)"
			)
		}
	}
	
	func deleteProduct(_ id: Int) async {
		do {
			try await service.deleteProduct(id)
			removeProductIfLoaded(id: id)
		} catch {
			print(
				"DEBUG: Failed to delete product with error: \(error.localizedDescription)"
			)
		}
	}
	
	
	///
	private func insertOrStartProducts(with product: Product) {
		switch loadingState {
			case .loaded(var products):
				products.insert(product, at: 0)
				loadingState = .loaded(products)
			default:
				loadingState = .loaded([product])
		}
	}
	
	private func replaceProductIfLoaded(with product: Product) {
		guard case .loaded(var products) = loadingState else {
			return
		}
		guard let index = products.firstIndex(where: { $0.id == product.id }) else {
			return
		}
		products[index] = product
		loadingState = .loaded(products)
	}
	
	private func removeProductIfLoaded(id: Int) {
		guard case .loaded(var products) = loadingState else {
			return
		}
		guard let index = products.firstIndex(where: { $0.id == id }) else {
			return
		}
		products.remove(at: index)
		loadingState = .loaded(products)
	}
}
