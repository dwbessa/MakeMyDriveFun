//
//  RouteStorageService.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 15/07/25.
//

import Foundation

protocol RouteStorageServiceProtocol {
    func saveRoute(_ route: Route, with searchParameters: RouteSearchParameters)
    func loadSavedRoutes() -> [SavedRoute]
    func deleteRoute(withId id: String)
    func clearAllRoutes()
}

struct RouteSearchParameters: Codable {
    let startAddress: String
    let endAddress: String
    let departureDate: Date
    let returnDate: Date
    let maxDeviation: String
    
    var displayName: String {
        return "\(startAddress) → \(endAddress)"
    }
}

struct SavedRoute: Codable, Identifiable {
    let id: String
    let route: Route
    let searchParameters: RouteSearchParameters
    let savedDate: Date
    
    init(route: Route, searchParameters: RouteSearchParameters) {
        self.id = UUID().uuidString
        self.route = route
        self.searchParameters = searchParameters
        self.savedDate = Date()
    }
}

final class RouteStorageService: RouteStorageServiceProtocol {
    private let userDefaults = UserDefaults.standard
    private let savedRoutesKey = "SavedRoutes"
    
    func saveRoute(_ route: Route, with searchParameters: RouteSearchParameters) {
        var savedRoutes = loadSavedRoutes()
        
        // Check if route already exists (same start/end addresses)
        if let existingIndex = savedRoutes.firstIndex(where: { 
            $0.searchParameters.startAddress == searchParameters.startAddress &&
            $0.searchParameters.endAddress == searchParameters.endAddress
        }) {
            // Update existing route
            savedRoutes[existingIndex] = SavedRoute(route: route, searchParameters: searchParameters)
        } else {
            // Add new route
            savedRoutes.append(SavedRoute(route: route, searchParameters: searchParameters))
        }
        
        // Keep only last 10 routes to avoid storage bloat
        if savedRoutes.count > 10 {
            savedRoutes = Array(savedRoutes.suffix(10))
        }
        
        // Save to UserDefaults
        if let encoded = try? JSONEncoder().encode(savedRoutes) {
            userDefaults.set(encoded, forKey: savedRoutesKey)
        }
    }
    
    func loadSavedRoutes() -> [SavedRoute] {
        guard let data = userDefaults.data(forKey: savedRoutesKey),
              let savedRoutes = try? JSONDecoder().decode([SavedRoute].self, from: data) else {
            return []
        }
        
        // Return routes sorted by saved date (most recent first)
        let sortedRoutes = savedRoutes.sorted { $0.savedDate > $1.savedDate }
        return sortedRoutes
    }
    
    func deleteRoute(withId id: String) {
        var savedRoutes = loadSavedRoutes()
        savedRoutes.removeAll { $0.id == id }
        
        if let encoded = try? JSONEncoder().encode(savedRoutes) {
            userDefaults.set(encoded, forKey: savedRoutesKey)
        }
    }
    
    func clearAllRoutes() {
        userDefaults.removeObject(forKey: savedRoutesKey)
    }
}
