//
//  ProductPayloads.swift
//  AdvancedNetworkingTutorial
//
//  Created by to2bage zero on 2026/6/23.
//

import Foundation

struct CreateProductRequest: Encodable {
	let title: String
	let price: Int
	let description: String
	let categoryId: Int
	let images: [String]
}

struct UpdateProductRequest: Encodable {
	let title: String
	let price: Int
}
