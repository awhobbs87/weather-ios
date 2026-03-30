# Weather iOS

Native iOS rebuild of the React weather app in this workspace.

## Status

- SwiftUI app scaffolded
- Current weather, hourly forecast, daily forecast, and location search implemented
- Open-Meteo forecast and geocoding wired up
- Reverse geocoding wired through Nominatim
- Radar map not rebuilt yet

## Requirements

- Xcode 16+
- iOS 17+
- `xcodegen` if regenerating the project from `project.yml`

## Setup

1. Install full Xcode and select it:
   `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`
2. Generate the project:
   `xcodegen generate`
3. Open `WeatherIOS.xcodeproj`
4. Run on an iPhone simulator

## Source Reference

Original web app: https://github.com/awhobbs87/weather-app
