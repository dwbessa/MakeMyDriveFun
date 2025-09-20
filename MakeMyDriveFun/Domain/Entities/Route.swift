//
//  Route.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

struct Route: Codable {
    let distance: String
    let maxRouteDeviation: String
    let latitude: Double
    let longitude: Double
    let points: [RoutePoint]
}

struct RoutePoint: Codable {
    let name: String
    let type: String
    let description: String
    let latitude: Double
    let longitude: Double
}

struct RouteRequest {
    let startAddress: String
    let endAddress: String
    let departureDate: Date
    let returnDate: Date
    let maxRouteDeviation: String
}
