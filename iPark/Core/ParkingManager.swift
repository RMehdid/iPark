//
//  ParkingManager.swift
//  iPark
//
//  Created by Mehdid, Samy Abderraouf on 08.02.26.
//

import Foundation
import Combine
import CoreLocation

final class ParkingManager: ObservableObject {

    static let shared = ParkingManager()

    @Published private(set) var currentParking: ParkingSpot?

    private let locationManager = LocationManager.shared
    private var cancellables = Set<AnyCancellable>()

    private var wasDriving = false

    private init() {
        observeDrivingState()
        loadSavedParking()
    }

    
    /// Keep track of speed and driving status, in order to detect parking
    private func observeDrivingState() {
        locationManager.$speed
            .sink { [weak self] speed in
                guard let self else { return }

                if speed > 5 {
                    self.wasDriving = true
                }

                if speed < 1, self.wasDriving {
                    self.saveParkingIfNeeded()
                    self.wasDriving = false
                }
            }
            .store(in: &cancellables)
    }

    
    /// Persists the parking spot into the phone's memory
    private func saveParkingIfNeeded() {
        guard let location = locationManager.lastLocation else { return }

        let parking = ParkingSpot(
            id: UUID(),
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            parkedAt: Date()
        )

        currentParking = parking
        saveToDisk(parking)
    }
}

/// Persistence extension
private extension ParkingManager {

    var storageKey: String { "saved_parking_spot" }

    func saveToDisk(_ parking: ParkingSpot) {
        if let data = try? JSONEncoder().encode(parking) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    func loadSavedParking() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let parking = try? JSONDecoder().decode(ParkingSpot.self, from: data)
        else { return }

        currentParking = parking
    }
}

/// Duration timer extension
extension ParkingManager {
    var parkingDuration: TimeInterval? {
        guard let parkedAt = currentParking?.parkedAt else { return nil }
        return Date().timeIntervalSince(parkedAt)
    }

    var parkingDurationFormatted: String? {
        guard let duration = parkingDuration else { return nil }
        let minutes = Int(duration / 60)
        let hours = Int(duration / 3600)
        if hours > 0 {
            return "\(hours)h \(minutes % 60)m"
        } else {
            return "\(minutes)m"
        }
    }
}

/// Parking clearning extension
extension ParkingManager {
    func clearParking() {
        currentParking = nil
        UserDefaults.standard.removeObject(forKey: "saved_parking_spot")
    }
}
