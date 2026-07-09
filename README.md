# Wasalt — Riyadh Metro

**Never miss your metro stop again.**

Wasalt is an iOS app that makes the Riyadh Metro accessible for people with hearing difficulties. Riders who can't rely on audio announcements pick their destination, and Wasalt tracks the trip with GPS and geofencing — then alerts them through **vibration patterns, flashlight strobes, and visual banners** as they approach and arrive at their station. The whole trip also lives on the Lock Screen and in the **Dynamic Island** as a Live Activity.

## Features

- **All 6 Riyadh Metro lines** with official station coordinates and route paths
- **Live Activity + Dynamic Island** — station-by-station progress, ETA, and next stop, visible without unlocking the phone
- **Live trip tracking** — ETA, remaining stations, upcoming stops, and progress in real time
- **Geofence-based detection** monitored by iOS itself, so alerts fire even in the background
- **Hearing-accessible alerts** — patterned vibration, flashlight strobe, and on-screen banners instead of sound
- **Wrong-direction detection** — warns you if the train is moving away from your destination
- **Smart line suggestions** — if your nearest station belongs to a different line, the app suggests it before the trip starts
- **Trip-only background tracking** — location runs in the background only during an active trip, then switches off
- **Arabic & English localization** with an accessible, intuitive interface

## How It Works

The rider selects a metro line and a destination station. Wasalt finds the nearest station, determines the travel direction, and registers three circular geofence regions around key points of the trip:

| Geofence | Radius | What happens on entry |
|---|---|---|
| **Approaching** | 500 m | Banner + vibration pattern: "your station is next" |
| **Arrival** | 250 m | Banner + vibration + **flashlight strobe**: time to get off |
| **Wrong direction** | 500 m | Warns the rider they're moving away from the destination |

Because geofencing is handled by iOS rather than the app lifecycle, region entry fires reliably even when the phone is locked — system notifications cover the background case, while in-app banners with vibration/flash patterns cover the foreground. Every trip auto-expires after 2.5 hours to stop long-running geofences, save battery, and reset the app to a safe state.

### The Live Activity
Starting a trip launches a Live Activity that mirrors the journey on the Lock Screen: the line (with its color), start and destination, ETA, stations remaining, and a progress track of the stations in between. In the Dynamic Island, the compact view keeps a glanceable ETA that switches to "next station" and "arriving" states as the trip progresses. It updates with every station passed and ends automatically with the trip.

### Privacy-Conscious Tracking
Background location updates are **off by default** and enabled only for the duration of an active trip — with the system's blue status indicator visible the whole time — then disabled again the moment the trip ends or expires.

## Architecture

MVVM with a small set of focused managers:

```
RiyadhMetro
├── Wasalt/
│   ├── App/             # App entry + root view
│   ├── Models/          # Station, MetroLine (6 lines), MetroData
│   │                    # (stations) + metro_lines.geojson
│   ├── Managers/        # LocationManager (GPS + geofences),
│   │                    # InAppAlertManager (banner/vibration/flash),
│   │                    # LocalNotificationManager (system alerts)
│   ├── Widgets/         # LiveActivityManager + activity attributes
│   ├── ViewModels/      # MetroTrip, Map, Onboarding, Permission, Splash
│   └── Views/           # MainView + sheets: StationPicker,
│                        # Tracking, Arrival, MetroLines
└── WasaltWidgets/       # Widget extension — Lock Screen &
                         # Dynamic Island Live Activity UI
```

- **`MetroTripViewModel`** — the trip engine: direction detection (forward/backward), progress, ETA, upcoming stations, wrong-direction checks, line suggestions, and the trip lifecycle driving the Live Activity
- **`LocationManager`** — GPS updates, geofence registration/teardown, trip-only background tracking, and the 2.5-hour trip expiry timer
- **`LiveActivityManager`** — starts, updates, and ends the ActivityKit Live Activity as the trip progresses
- **`InAppAlertManager`** — drives the accessible alert pattern: a timer toggles vibration (and the torch on arrival) every 0.35 s
- **`MapViewModel`** — loads metro routes from GeoJSON and renders them as smooth polylines using Catmull-Rom spline interpolation

## Tech Stack

| Layer | Technology |
|---|---|
| Language / UI | Swift · SwiftUI |
| Live Activity | ActivityKit · WidgetKit (Lock Screen + Dynamic Island) |
| Location | CoreLocation · MapKit (geofencing, GeoJSON routes) |
| Alerts | AVFoundation (torch) · UserNotifications · haptics |
| Architecture | MVVM — no external dependencies |
| Localization | Arabic · English |
| Data | Official Riyadh Metro station coordinates + line GeoJSON |

## Requirements

- Xcode with iOS **26.0+** deployment target
- A real iPhone — geofencing, vibration, the flashlight, and Live Activities can't be meaningfully tested in the simulator
- Location ("Always" recommended) and notification permissions
