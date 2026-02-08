//
//  ParkingSpot.swift
//  iPark
//
//  Created by Mehdid, Samy Abderraouf on 08.02.26.
//

import Foundation
import CoreLocation

struct ParkingSpot: Identifiable, Codable {
    let id: UUID
    let latitude: Double
    let longitude: Double
    let parkedAt: Date
    var note: String?
}
