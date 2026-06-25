 //
//  APIRoute.swift
//  AdvancedNetworkingTutorial
//
//  Created by to2bage zero on 2026/6/25.
//

import Foundation

enum APIRoute {
	case products(ProductEndpointPath)
	
	var path: String {
		switch self {
			case .products(let productEndpointPath):
				productEndpointPath.path
		}
	}
}
