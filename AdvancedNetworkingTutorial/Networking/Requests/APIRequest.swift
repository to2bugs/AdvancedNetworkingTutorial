//
//  APIRequest.swift
//  AdvancedNetworkingTutorial
//
//  Created by to2bage zero on 2026/6/24.
//

/**
 闭包 { _, new in new } 的含义

 闭包接收两个参数：
 第一个参数（用 _ 表示）是原来字典（即 defaultHeaders）中的值。
 第二个参数 new 是新字典（即 self.headers）中的值。

 闭包直接返回 new，意思是：发生 key 冲突时，优先使用 self.headers 中的值。
 */

import Foundation

struct APIRequest<Response: Decodable> {
	let method: HTTPMethod
	let path: APIRoute
	var queryItems: [URLQueryItem]
	var headers: [String: String]
	var body: Data?
	
	// 并非每一个请求，都需要包含一个请求的body
	// 用于GET和DELETE
	init(
		method: HTTPMethod,
		path: APIRoute,
		queryItems: [URLQueryItem] = [],
		headers: [String : String] = [:],
		body: Data? = nil
	) {
		self.method = method
		self.path = path
		self.queryItems = queryItems
		self.headers = headers
		self.body = body
	}
	
	// 用于PUT和POST
	init<Body: Encodable>(
		method: HTTPMethod,
		path: APIRoute,
		queryItems: [URLQueryItem] = [],
		headers: [String : String] = [:],
		encoder: JSONEncoder = JSONEncoder(),
		body: Body
	) throws {
		self.method = method
		self.path = path
		self.queryItems = queryItems
		self.headers = headers
		self.body = try encoder.encode(body)
		
		if self.headers["Content-Type"] == nil {
			self.headers["Content-Type"] = "application/json"
		}
	}
}

extension APIRequest {
	/// 创建URLRequest
	func makeURLRequest(baseURL: URL, defaultHeaders: [String: String] = [:]) throws -> URLRequest {
		guard var components = URLComponents(
			url: baseURL.appendingPathComponent(path.path),
			resolvingAgainstBaseURL: true
		) else {
			throw URLError(.badURL)
		}
		
		if !self.queryItems.isEmpty {
			components.queryItems = self.queryItems
		}
		
		guard let url = components.url else {
			throw URLError(.badURL)
		}
		
		var request = URLRequest(url: url)
		request.httpMethod = self.method.rawValue
		
		var mergedHeaders = defaultHeaders
		// merge 的作用是将请求自定义的 Headers 与默认 Headers 进行合并，并且让自定义 Headers 优先
		mergedHeaders.merge(self.headers) { _, new in
			new
		}
		request.allHTTPHeaderFields = mergedHeaders
		
		request.httpBody = self.body
		
		return request
	}
}
