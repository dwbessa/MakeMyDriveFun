//
//  RouteSearchViewModel.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

final class RouteSearchViewModel: ObservableObject {
    @Published var state: RouteSearchState = .idle
    @Published var startAddress: String = ""
    @Published var endAddress: String = ""
    @Published var departureDate: Date = Date()
    @Published var returnDate: Date = Date()
    @Published var maxDeviation: String = ""
    
    private let getRouteUseCase: GetRouteUseCaseProtocol
    
    init(getRouteUseCase: GetRouteUseCaseProtocol) {
        self.getRouteUseCase = getRouteUseCase
    }
    
    func searchRoute() async {
        await MainActor.run {
            state = .loading
        }
        
        do {
            let request = RouteRequest(
                startAddress: startAddress,
                endAddress: endAddress,
                departureDate: departureDate,
                returnDate: returnDate,
                maxRouteDeviation: maxDeviation
            )
            
            let route = try await getRouteUseCase.execute(request: request)
            await MainActor.run {
                state = .success(route)
            }
        } catch {
            await MainActor.run {
                state = .error(error)
            }
        }
    }
    
    func resetState() {
        Task { @MainActor in
            state = .idle
        }
    }
}

enum RouteSearchState {
    case idle
    case loading
    case success(Route)
    case error(Error)
}

extension RouteSearchState: Equatable {
    static func == (lhs: RouteSearchState, rhs: RouteSearchState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.loading, .loading):
            return true
        case (.success(let route1), .success(let route2)):
            return route1.distance == route2.distance
        case (.error(let error1), .error(let error2)):
            return error1.localizedDescription == error2.localizedDescription
        default:
            return false
        }
    }
}
