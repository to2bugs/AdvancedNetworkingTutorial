//
//  ProductEndpoint.swift
//  AdvancedNetworkingTutorial
//
//  Created by to2bage zero on 2026/6/24.
//

import Foundation

enum ProductEndpointPath {
	case list
	case byID(Int)
	
	var path: String {
		switch self {
			case .list:
				"products"
			case .byID(let id):
				"products/\(id)"
		}
	}
}
