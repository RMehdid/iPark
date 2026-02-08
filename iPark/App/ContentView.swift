//
//  ContentView.swift
//  iPark
//
//  Created by Mehdid, Samy Abderraouf on 08.02.26.
//

import SwiftUI

struct ContentView: View {

    @StateObject private var parkingManager = ParkingManager.shared
    @StateObject private var locationManager = LocationManager.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {

                if let parking = parkingManager.currentParking {
                    Text("🅿️ Parked for \(parkingManager.parkingDurationFormatted ?? "--")")

                    NavigationLink("Show parked car") {
                        ParkingMapView(parking: parking)
                    }

                    Button("Clear Parking") {
                        parkingManager.clearParking()
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)

                } else {
                    Text("No parking saved yet")
                }
            }
            .task(locationManager.requestPermission)
            .navigationTitle("Parking Genius")
        }
    }
}

#Preview {
    ContentView()
}
