//
//  Constants.swift
//  MakeMyDriveFun
//
//  Created by Daniel Wing Bessa on 14/07/25.
//

import Foundation

enum Constants {
    enum API {
        static let baseURL = "https://makedrivefunbr.vercel.app"
    }
    
    enum UI {
        static let defaultPadding: CGFloat = 16
        static let buttonHeight: CGFloat = 50
        static let cornerRadius: CGFloat = 8
        static let mapHeightMultiplier: CGFloat = 0.4
    }
    
    enum DateFormat {
        static let apiFormat = "yyyy-MM-dd"
        static let displayFormat = "MMM dd, yyyy"
    }
    
    enum Strings {
        static let appTitle = "Make My Drive Fun"
        static let planYourDrive = "Plan Your Drive"
        static let findFunLocations = "Find Fun Locations"
        static let funLocationsOnRoute = "Fun Locations on Route"
        static let startAddressPlaceholder = "Start Address"
        static let endAddressPlaceholder = "End Address"
        static let maxDeviationPlaceholder = "Max Deviation (km)"
        static let departureDate = "Departure Date"
        static let returnDate = "Return Date"
        static let done = "Done"
        static let ok = "OK"
        static let error = "Error"
        static let networkError = "Network Error"
        static let missingInformation = "Missing Information"
        static let fillAllFields = "Please fill out all fields."
    }
}
