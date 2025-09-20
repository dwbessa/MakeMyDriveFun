//
//  Configuration.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

struct Configuration {
    static let shared = Configuration()
    
    private init() {}
    
    var apiBaseURL: String {
        return Constants.API.baseURL
    }
    
    var isDebugMode: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
    
    var requestTimeout: TimeInterval {
        return 30.0
    }
    
    var locationAccuracy: Double {
        return 100.0 // meters
    }
}
