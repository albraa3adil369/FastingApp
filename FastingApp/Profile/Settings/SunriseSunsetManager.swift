//
//  LocationManager.swift
//  FastingApp
//
//  Created by Albraa Adil on 3/8/25.
//

import Solar
import CoreLocation

class SunriseSunsetManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var sunrise: Date?
    @Published var sunset: Date?
    @Published var locationPermissionGranted: Bool = false
    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
//        locationManager.requestWhenInUseAuthorization()
//        locationManager.startUpdatingLocation()
    }
    
    func checkLocationPermission() {
        let status = locationManager.authorizationStatus
        switch status {
        case .notDetermined:
            // Request permission; delegate will update locationPermissionGranted.
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            self.locationPermissionGranted = false
        case .authorizedWhenInUse, .authorizedAlways:
            self.locationPermissionGranted = true
            locationManager.startUpdatingLocation()
        @unknown default:
            self.locationPermissionGranted = false
        }
    }

    private func calculateSunTimes(for coordinate: CLLocationCoordinate2D) {
        guard let solar = Solar(for: Date(), coordinate: coordinate) else { return }
        
        DispatchQueue.main.async {
            // Convert UTC times to local time zone
            self.sunrise = solar.sunrise//?.convertToLocalTime()
            self.sunset = solar.sunset//?.convertToLocalTime()
        }
    }

    // MARK: - CLLocationManagerDelegate
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        calculateSunTimes(for: location.coordinate)
        manager.stopUpdatingLocation()
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            self.locationPermissionGranted = true
            manager.startUpdatingLocation()
        case .notDetermined:
            break // Still waiting for the user’s response.
        default:
            self.locationPermissionGranted = false
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error)")
    }
}

// Date extension for time zone conversion
extension Date {
    func convertToLocalTime() -> Date {
        let secondsFromGMT = TimeInterval(TimeZone.current.secondsFromGMT(for: self))
        return addingTimeInterval(secondsFromGMT)
    }
}
// Date extension for daytime check
extension Date {
    func isDaytime(sunrise: Date, sunset: Date) -> Bool {
        let calendar = Calendar.current
        let current = calendar.dateComponents([.hour, .minute], from: self)
        let start = calendar.dateComponents([.hour, .minute], from: sunrise)
        let end = calendar.dateComponents([.hour, .minute], from: sunset)
        
        let currentMinutes = current.hour! * 60 + current.minute!
        let sunriseMinutes = start.hour! * 60 + start.minute!
        let sunsetMinutes = end.hour! * 60 + end.minute!
        print(sunriseMinutes, sunsetMinutes, currentMinutes)
        
        return currentMinutes >= sunriseMinutes && currentMinutes < sunsetMinutes
    }
}
//struct SolarCalculator {
//    static func isDaytime(location: CLLocation) -> Bool {
//        let solar = Solar(for: Date(), coordinate: location.coordinate)
//        return solar?.isDaytime ?? true
//    }
//}
