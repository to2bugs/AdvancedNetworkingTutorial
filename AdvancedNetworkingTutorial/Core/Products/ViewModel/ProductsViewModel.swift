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
    
    func loadProducts() async {
        self.products = Product.mockProducts
    }
}


