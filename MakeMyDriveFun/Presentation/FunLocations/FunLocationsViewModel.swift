//
//  FunLocationsViewModel.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

final class FunLocationsViewModel: ObservableObject {
    @Published var routePoints: [RoutePoint] = []
    @Published var selectedPoint: RoutePoint?
    
    init(routePoints: [RoutePoint]) {
        self.routePoints = routePoints
    }
    
    func selectPoint(at index: Int) {
        guard index < routePoints.count else { return }
        selectedPoint = routePoints[index]
    }
    
    func deselectPoint() {
        selectedPoint = nil
    }
}
