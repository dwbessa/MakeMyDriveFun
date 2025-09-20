//
//  RouteRemoteDataSource.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

protocol RouteRemoteDataSourceProtocol {
    func getRoute(request: RouteRequestDTO) async throws -> RouteResponseDTO
}

final class RouteRemoteDataSource: RouteRemoteDataSourceProtocol {
    private let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }
    
    func getRoute(request: RouteRequestDTO) async throws -> RouteResponseDTO {
        let endpoint = RouteEndpoint.getRoute(request: request)
        return try await networkService.request(endpoint: endpoint)
    }
}

// MARK: - API Endpoints

enum RouteEndpoint {
    case getRoute(request: RouteRequestDTO)
}

extension RouteEndpoint: EndpointProtocol {
    var baseURL: String {
        return "https://makedrivefunbr.vercel.app"
    }
    
    var path: String {
        switch self {
        case .getRoute:
            return "/get-route"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getRoute:
            return .POST
        }
    }
    
    var headers: [String: String]? {
        return ["Content-Type": "application/json"]
    }
    
    var body: Data? {
        switch self {
        case .getRoute(let request):
            return try? JSONEncoder().encode(request)
        }
    }
}
