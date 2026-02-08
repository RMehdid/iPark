//
//  ParkingMapView.swift
//  iPark
//
//  Created by Mehdid, Samy Abderraouf on 08.02.26.
//

import SwiftUI

import SwiftUI
import MapKit

import SwiftUI
import MapKit

struct ParkingMapView: View {

    let parking: ParkingSpot

    @State private var cameraPosition: MapCameraPosition

    init(parking: ParkingSpot) {
        self.parking = parking

        let coordinate = CLLocationCoordinate2D(
            latitude: parking.latitude,
            longitude: parking.longitude
        )

        _cameraPosition = State(
            initialValue: .region(
                MKCoordinateRegion(
                    center: coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
                )
            )
        )
    }

    var body: some View {
        VStack(spacing: 0) {

            Map(position: $cameraPosition) {
                Marker("Parked Car", coordinate: CLLocationCoordinate2D(
                    latitude: parking.latitude,
                    longitude: parking.longitude
                ))
            }

            Button {
                 openWalkingDirections()
            } label: {
                Label("Navigate back to car", systemImage: "figure.walk")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .padding()
        }
        .navigationTitle("Parked Car")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ParkingMapView(parking: ParkingSpot(id: UUID(), latitude: 2893223, longitude: 2321321, parkedAt: .now))
}

private extension ParkingMapView {

    func openWalkingDirections() {
        // Create a CLLocation directly
        let location = CLLocation(latitude: parking.latitude, longitude: parking.longitude)

        // Create MKMapItem using new initializer
        let mapItem = MKMapItem(
            location: location,
            address: MKAddress(fullAddress: "Parked Car", shortAddress: "Parked Car")
        )

        // Launch Apple Maps in walking mode
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
        ])
    }
}
