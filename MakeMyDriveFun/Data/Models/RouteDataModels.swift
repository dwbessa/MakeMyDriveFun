//
//  RouteDataModels.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

// MARK: - Data Transfer Objects (DTOs)

struct RouteRequestDTO: Codable {
    let start_address: String
    let end_address: String
    let date_of_going: String
    let date_of_returning: String
    let max_route_desviation: String
}

struct RouteResponseDTO: Codable {
    let ai_response: AIResponse
}

struct AIResponse: Codable {
    let distance: String
    let max_route_desviation: String
    let latitude: String
    let longitude: String
    let route_points: [RoutePointDTO]
}

struct RoutePointDTO: Codable {
    let name: String
    let type: String
    let description: String
    let latitude: String
    let longitude: String
}

// MARK: - Data Mappers

extension RouteRequestDTO {
    init(from domainModel: RouteRequest) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        self.start_address = domainModel.startAddress
        self.end_address = domainModel.endAddress
        self.date_of_going = dateFormatter.string(from: domainModel.departureDate)
        self.date_of_returning = dateFormatter.string(from: domainModel.returnDate)
        self.max_route_desviation = domainModel.maxRouteDeviation
    }
}

extension RouteResponseDTO {
    func toDomainModel() -> Route {
        let points = ai_response.route_points.map { $0.toDomainModel() }
        
        return Route(
            distance: ai_response.distance,
            maxRouteDeviation: ai_response.max_route_desviation,
            latitude: Double(ai_response.latitude) ?? 0.0,
            longitude: Double(ai_response.longitude) ?? 0.0,
            points: points
        )
    }
}

extension RoutePointDTO {
    func toDomainModel() -> RoutePoint {
        return RoutePoint(
            name: name,
            type: type,
            description: description,
            latitude: Double(latitude) ?? 0.0,
            longitude: Double(longitude) ?? 0.0
        )
    }
}
