//
//  CarPlaySceneDelegate.swift
//  iPark
//
//  Created by Mehdid, Samy Abderraouf on 08.02.26.
//

import CarPlay
import MapKit
import CoreLocation

class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {

    var interfaceController: CPInterfaceController?

    // Called when CarPlay connects
    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        self.interfaceController = interfaceController

        // Show the parking list as root
        showParkingList()
    }

    // MARK: - List Template

    func showParkingList() {
        guard let parking = ParkingManager.shared.currentParking,
              let interfaceController = interfaceController else { return }

        let listItem = CPListItem(
            text: "🅿️ Parked Car",
            detailText: "Tap to navigate"
        )
        listItem.handler = { [weak self] _, _ in
            self?.showParkingMap(parking: parking)
        }

        let section = CPListSection(items: [listItem])
        let listTemplate = CPListTemplate(title: "Parking Genius", sections: [section])

        // Modern iOS 26+: setRootTemplate is OK for initial root
        interfaceController.setRootTemplate(listTemplate, animated: true, completion: nil)
    }

    // MARK: - Map Template

    func showParkingMap(parking: ParkingSpot) {
        guard let interfaceController = interfaceController,
              let trip = makeParkingTrip(parking: parking) else {
            return
        }

        let mapTemplate = CPMapTemplate()

        // Show the trip preview
        mapTemplate.showTripPreviews([trip], textConfiguration: nil)

        // Set as root template for now
        interfaceController.setRootTemplate(mapTemplate, animated: true, completion: nil)
    }

    // MARK: - Create CPTrip

    private func makeParkingTrip(parking: ParkingSpot) -> CPTrip? {
        // 1️⃣ Origin: user's current location
        guard let userLocation = LocationManager.shared.lastLocation else { return nil }

        let originItem = MKMapItem(
            location: userLocation,
            address: nil
        )
        originItem.name = "Current Location"

        // 2️⃣ Destination: parked car
        let destinationItem = MKMapItem(
            location: CLLocation(latitude: parking.latitude, longitude: parking.longitude),
            address: nil
        )
        destinationItem.name = "Parked Car"

        // 3️⃣ Route choice
        let routeChoice = CPRouteChoice(
            summaryVariants: ["Parked Car"],
            additionalInformationVariants: [],
            selectionSummaryVariants: []
        )

        // 4️⃣ Build CPTrip
        let trip = CPTrip(
            origin: originItem,
            destination: destinationItem,
            routeChoices: [routeChoice]
        )

        return trip
    }
}
