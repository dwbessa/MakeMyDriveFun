//
//  NetworkService.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

protocol NetworkServiceProtocol {
    func request<T: Codable>(endpoint: EndpointProtocol) async throws -> T
}

final class NetworkService: NetworkServiceProtocol {
    private let urlSession: URLSession
    
    init(urlSession: URLSession = .shared) {
        // Configure URLSession with longer timeout for API requests
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 60.0 // 60 seconds
        configuration.timeoutIntervalForResource = 120.0 // 120 seconds
        
        self.urlSession = URLSession(configuration: configuration)
    }
    
    func request<T: Codable>(endpoint: EndpointProtocol) async throws -> T {
        return try await requestWithRetry(endpoint: endpoint, retryCount: 3)
    }
    
    private func requestWithRetry<T: Codable>(endpoint: EndpointProtocol, retryCount: Int) async throws -> T {
        guard let url = URL(string: endpoint.baseURL + endpoint.path) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body
        
        endpoint.headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        do {
            let (data, response) = try await urlSession.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            guard 200...299 ~= httpResponse.statusCode else {
                throw NetworkError.httpError(httpResponse.statusCode)
            }
            
            do {
                let result = try JSONDecoder().decode(T.self, from: data)
                return result
            } catch {
                throw NetworkError.decodingError(error)
            }
        } catch {
            // Handle timeout errors specifically
            if let urlError = error as? URLError {
                if urlError.code == .timedOut {
                    if retryCount > 0 {
                        // Wait a bit before retrying
                        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
                        return try await requestWithRetry(endpoint: endpoint, retryCount: retryCount - 1)
                    } else {
                        throw NetworkError.timeoutError
                    }
                }
            }
            
            if error is NetworkError {
                throw error
            } else {
                throw NetworkError.networkError(error)
            }
        }
    }
}

// MARK: - Network Protocol

protocol EndpointProtocol {
    var baseURL: String { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String]? { get }
    var body: Data? { get }
}

enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
}

enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case networkError(Error)
    case decodingError(Error)
    case timeoutError
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response"
        case .httpError(let statusCode):
            return "HTTP error with status code: \(statusCode)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .timeoutError:
            return "Request timed out. Please check your internet connection and try again."
        }
    }
}
