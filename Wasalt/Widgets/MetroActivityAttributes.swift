//
//  MetroActivityAttributes.swift
//  Wasalt
//

import ActivityKit
import Foundation

struct MetroActivityAttributes: ActivityAttributes {
    
    public struct ContentState: Codable, Hashable {
        var startStation: String
        var destination: String
        var etaMinutes: Int
        var stationsRemaining: Int
        var nextStation: String
        
        // NEW
        var stations: [String]
        var currentStationIndex: Int
    }
    
    var lineName: String
    var lineColor: String
}
