//
//  GetRouteUseCase.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

protocol GetRouteUseCaseProtocol {
    func execute(request: RouteRequest) async throws -> Route
}

final class GetRouteUseCase: GetRouteUseCaseProtocol {
    private let repository: RouteRepositoryProtocol
    
    init(repository: RouteRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(request: RouteRequest) async throws -> Route {
        // Validate business rules
        try validateRequest(request)
        
        // Execute the use case
        return try await repository.getRoute(request: request)
    }
    
    private func validateRequest(_ request: RouteRequest) throws {
        guard !request.startAddress.isEmpty else {
            throw ValidationError.emptyStartAddress
        }
        
        guard !request.endAddress.isEmpty else {
            throw ValidationError.emptyEndAddress
        }
        
        guard request.departureDate <= request.returnDate else {
            throw ValidationError.invalidDateRange
        }
    }
}

enum ValidationError: Error {
    case emptyStartAddress
    case emptyEndAddress
    case invalidDateRange
}

extension ValidationError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .emptyStartAddress:
            return "Start address cannot be empty"
        case .emptyEndAddress:
            return "End address cannot be empty"
        case .invalidDateRange:
            return "Return date must be after departure date"
        }
    }
}
