//
//  APIClient.swift
//  AdvancedNetworkingTutorial
//
//  Created by to2bage zero on 2026/6/25.
//

import Foundation

struct APIClient {
	let baseURL: URL
	var session: URLSession = .shared // 作为单独的参数是为了可能会修改其配置
	var decoder: JSONDecoder = JSONDecoder() // 作为单独的参数是为了可能会修改其配置
	
	func execute<Response: Decodable>(_ apiRequest: APIRequest<Response>) async throws -> Response {
		do {
			let request = try apiRequest.makeURLRequest(baseURL: baseURL)
			
			let (data, response) = try await session.data(for: request)
			
			guard let httpResponse = response as? HTTPURLResponse else {
				throw NetworkError.invalidResponse
			}
			guard 200..<300 ~= httpResponse.statusCode else {
				throw NetworkError.httpStatus(code: httpResponse.statusCode)
			}
			
			return try decoder.decode(Response.self, from: data)
		} catch {
			let mapped: NetworkError = NetworkErrorMapper.map(error)
			throw mapped
		}
	}
}
