//
//  APIClient.swift
//  AdvancedNetworkingTutorial
//
//  Created by to2bage zero on 2026/6/25.
//

import Foundation

struct APIClient {
	let baseURL: URL
	var session: URLSession = .shared
	var decoder: JSONDecoder = JSONDecoder()
	
	func execute<Response: Decodable>(_ apiRequest: APIRequest<Response>) async throws -> Response {
		let request = try apiRequest.makeURLRequest(baseURL: baseURL)
		
		let (data, response) = try await session.data(for: request)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200..<300 ~= httpResponse.statusCode else {
			let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
			print("Create Failed: \(httpResponse.statusCode) - \(bodyString)")
			
			throw URLError(.badServerResponse)
		}
		
		return try decoder.decode(Response.self, from: data)
	}
}
