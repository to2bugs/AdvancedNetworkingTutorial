//
//  LoadingState.swift
//  AdvancedNetworkingTutorial
//
//  Created by to2bage zero on 2026/6/26.
//

import Foundation

enum LoadingState<Value: Decodable> {
	case idle
	case loading
	case empty
	case error(String)
	case loaded(Value)
}
