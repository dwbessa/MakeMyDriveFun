//
//  RouteRepository.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

final class RouteRepository: RouteRepositoryProtocol {
    private let remoteDataSource: RouteRemoteDataSourceProtocol
    
    init(remoteDataSource: RouteRemoteDataSourceProtocol) {
        self.remoteDataSource = remoteDataSource
    }
    
    func getRoute(request: RouteRequest) async throws -> Route {
        do {
            let requestDTO = RouteRequestDTO(from: request)
            let responseDTO = try await remoteDataSource.getRoute(request: requestDTO)
            return responseDTO.toDomainModel()
        } catch {
            throw RouteError.networkError(error)
        }
    }
}
