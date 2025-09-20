//
//  DependencyContainer.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

final class DependencyContainer {
    static let shared = DependencyContainer()
    
    private init() {}
    
    // MARK: - Infrastructure
    
    lazy var networkService: NetworkServiceProtocol = {
        return NetworkService()
    }()
    
    lazy var locationService: LocationServiceProtocol = {
        return LocationService()
    }()
    
    lazy var routeStorageService: RouteStorageServiceProtocol = {
        return RouteStorageService()
    }()
    
    // MARK: - Data
    
    lazy var routeRemoteDataSource: RouteRemoteDataSourceProtocol = {
        return RouteRemoteDataSource(networkService: networkService)
    }()
    
    lazy var routeRepository: RouteRepositoryProtocol = {
        return RouteRepository(remoteDataSource: routeRemoteDataSource)
    }()
    
    // MARK: - Domain
    
    lazy var getRouteUseCase: GetRouteUseCaseProtocol = {
        return GetRouteUseCase(repository: routeRepository)
    }()
    
    // MARK: - Presentation
    
    func makeRouteSearchViewModel() -> RouteSearchViewModel {
        return RouteSearchViewModel(getRouteUseCase: getRouteUseCase)
    }
    
    func makeRouteSearchViewController() -> RouteSearchViewController {
        let viewModel = makeRouteSearchViewModel()
        return RouteSearchViewController(
            viewModel: viewModel,
            locationService: locationService,
            storageService: routeStorageService
        )
    }
    
    func makeSavedRoutesViewController() -> SavedRoutesViewController {
        return SavedRoutesViewController(storageService: routeStorageService)
    }
    
    func makeFunLocationsViewModel(routePoints: [RoutePoint]) -> FunLocationsViewModel {
        return FunLocationsViewModel(routePoints: routePoints)
    }
}
