import WeatherKit
import CoreLocation
import Foundation

func names<T: RawRepresentable & CaseIterable>(_ t: T.Type) where T.RawValue == String {
    let all = Array(t.allCases)
    let own = all.map { "\($0.rawValue)" }, cases = all.map { String(reflecting: $0).split(separator: ".").last.map(String.init) ?? "" }
    print("\(t): \(all.count) cases, raw value is the case name: \(zip(own, cases).filter { $0 == $1 }.count)")
}
func order<T: Equatable & CaseIterable>(_ t: T.Type, _ guess: [T]) {
    print("\(t): order equals the guess: \(Array(t.allCases) == guess), as a set: \(guess.allSatisfy { Array(t.allCases).contains($0) } && guess.count == t.allCases.count)")
}
names(WeatherCondition.self); names(WeatherSeverity.self); names(Precipitation.self); names(PressureTrend.self); names(MoonPhase.self)
names(Wind.CompassDirection.self); names(UVIndex.ExposureCategory.self)
order(MoonPhase.self, [.new, .waxingCrescent, .firstQuarter, .waxingGibbous, .full, .waningGibbous, .lastQuarter, .waningCrescent])
order(UVIndex.ExposureCategory.self, [.low, .moderate, .high, .veryHigh, .extreme])
order(Wind.CompassDirection.self, [.north, .northNortheast, .northeast, .eastNortheast, .east, .eastSoutheast, .southeast, .southSoutheast, .south, .southSouthwest, .southwest, .westSouthwest, .west, .westNorthwest, .northwest, .northNorthwest])
order(PressureTrend.self, [.rising, .falling, .steady])
order(WeatherSeverity.self, [.minor, .moderate, .severe, .extreme, .unknown])
order(Precipitation.self, [.none, .hail, .mixed, .rain, .sleet, .snow])
order(WeatherCondition.self, WeatherCondition.allCases.sorted { $0.rawValue < $1.rawValue })
for c in UVIndex.ExposureCategory.allCases { print("uv \(c.rawValue) range \(c.rangeValue.lowerBound) \(c.rangeValue.upperBound == Int.max ? -1 : c.rangeValue.upperBound)") }
print("uv low < extreme \(UVIndex.ExposureCategory.low < .extreme), veryHigh < high \(UVIndex.ExposureCategory.veryHigh < .high)")
let moons: [(MoonPhase, String)] = [(.new, "moonphase.new.moon"), (.waxingCrescent, "moonphase.waxing.crescent"), (.firstQuarter, "moonphase.first.quarter"), (.waxingGibbous, "moonphase.waxing.gibbous"), (.full, "moonphase.full.moon"), (.waningGibbous, "moonphase.waning.gibbous"), (.lastQuarter, "moonphase.last.quarter"), (.waningCrescent, "moonphase.waning.crescent")]
print("moon symbols equal to the guess: \(moons.map { $0.symbolName == $1 ? 1 : 0 })")
print("abbreviations equal to N, NNE, ...: \(zip(Wind.CompassDirection.allCases, ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]).filter { $0.abbreviation == $1 }.count)")
print("kinds raw equal: \([(WeatherAvailability.AvailabilityKind.available, "available"), (.temporarilyUnavailable, "temporarilyUnavailable"), (.unknown, "unknown"), (.unsupported, "unsupported")].map { $0.rawValue == $1 ? 1 : 0 })")
print("empty description: \(WeatherCondition.allCases.filter { $0.description.isEmpty || $0.accessibilityDescription.isEmpty }.count)")
for e in [WeatherError.permissionDenied, .unknown] { print("error \(e == .unknown ? "unknown" : "denied"): description \(e.errorDescription?.isEmpty == false) reason \(e.failureReason?.isEmpty == false) anchor \(e.helpAnchor?.isEmpty == false) suggestion \(e.recoverySuggestion?.isEmpty == false)") }
print("shared is one object \(WeatherService.shared === WeatherService.shared), a new one is another \(WeatherService() !== WeatherService.shared)")
func show(_ what: String, _ e: any Error) {
    print("\(what): WeatherError \(e is WeatherError), denied \((e as? WeatherError) == .permissionDenied), unknown \((e as? WeatherError) == .unknown), code \((e as NSError).code), name length \((e as NSError).domain.count)")
}
let place = CLLocation(latitude: 40.71, longitude: -74.0)
let timeout = Task { try await Task.sleep(nanoseconds: 60_000_000_000); print("no answer"); exit(1) }
do { _ = try await WeatherService.shared.weather(for: place); print("weather came") } catch { show("weather", error) }
do { _ = try await WeatherService.shared.weather(for: place, including: .current); print("current came") } catch { show("current", error) }
do { _ = try await WeatherService.shared.weather(for: place, including: .alerts, .minute); print("two came") } catch { show("two", error) }
do { _ = try await WeatherService.shared.attribution; print("attribution came") } catch { show("attribution", error) }
timeout.cancel()
