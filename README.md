# 🏎️ AutoForge

<div align="center">

[![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Powered by AppForge](https://img.shields.io/badge/Powered%20by-AppForge%200.0.2-673AB7?logo=dart&logoColor=white)](https://pub.dev/packages/appforge)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Embedded%20Linux%20|%20AGL%20|%20macOS%20|%20Android%20Automotive-green)](https://github.com)

**Production-Grade In-Vehicle Infotainment (IVI) & Digital Cockpit System for Flutter.**  
*Real interactive vector car body, live OpenStreetMap navigation, persistent automotive HVAC dock, 60+ FPS reactive gauges, and real SAE J1979 OBD-II telemetry.*

</div>

---

## 🌟 Real Automotive Architecture

Unlike basic prototypes, **AutoForge** mirrors the architecture of production flagship automotive displays (Tesla OS v12, Polestar / Volvo Android Automotive, and Mercedes MBUX):

```text
┌────────────────────────────────────────────────────────────────────────┐
│                        Top Glanceable Status Bar                       │
│   [READY Indicator]  [24°C Outside]  [Live Clock]  [5G LTE]  [BiDi AR] │
├────────────────────────────────────────────────────────────────────────┤
│                                                                        │
│  [ Active Module Viewport: 1280x720 Automotive Reference Canvas ]      │
│                                                                        │
│  ├── 🏎️ Cluster: 60 FPS Radial Speedometer, Power Dial, 3D ADAS Lane   │
│  ├── 🚗 Car Body: Interactive 4-Door / Frunk / Trunk / Headlight Tap   │
│  ├── 🗺️ Real Map: Live OpenStreetMap with Superchargers & Turn Banner   │
│  ├── ❄️ Climate: Dual-Zone HVAC Pods & Multi-Step Seat Warmers        │
│  ├── 🎵 Media: 16-Band Dynamic EQ Spectrum Visualizer & Queue Browser  │
│  └── ⚡ OBD-II: Real ELM327 Wi-Fi / BT Socket Interface & DTC Scanner  │
│                                                                        │
├────────────────────────────────────────────────────────────────────────┤
│             Persistent Bottom Automotive Dock (Tesla/MBUX)             │
│ [Driver Temp] [Seat Heat] [Defrost] [App Drawer] [Mini-Media] [Pass Temp]│
└────────────────────────────────────────────────────────────────────────┘
```

---

## 🚘 Real Automotive Features

### 1. 🚗 Interactive Vehicle Body Canvas (`InteractiveCarCanvas`)
* **Tappable Hotspots:** Tap doors (**FL, FR, RL, RR**), **Frunk**, or **Trunk** to open/close them with animated door swing and visual ajar warnings.
* **Headlights & Projection Beams:** Toggling headlights projects realistic glowing light cones ahead of the vehicle.
* **Charge Port:** Tap to open/close the charge flap with an animated green/amber charging pulse.
* **Live Wheel TPMS:** Real-time PSI badges placed accurately at all four wheels.
* **Security Controls:** Toggle vehicle walk-away lock and Sentry Mode.

### 2. 🗺️ Real Navigation Map (`LiveMapView`)
* **Interactive OpenStreetMap Tiles:** Full pan, zoom (+ / -), and recenter on vehicle.
* **Dark Automotive Night Filter:** Inverts standard tiles to deep OLED blacks to prevent driver glare.
* **Active EV Polyline Route:** Live route tracking to destination with turn-by-turn guidance banner.
* **EV Supercharger Markers:** Live station pins along the corridor.

### 3. ⚡ Real SAE J1979 OBD-II Engine (`ObdDiagnosticsView`)
* **ELM327 Wi-Fi / BT Socket:** Direct TCP connection to OBD-II dongles (default `192.168.0.10:35000`) or autonomous high-frequency CAN-bus simulator.
* **Live Standard PIDs:**
  * PID `010C`: Engine RPM
  * PID `010D`: Vehicle Speed
  * PID `0105`: Coolant Temperature
  * PID `0111`: Throttle Position %
  * PID `0104`: Engine Load %
  * `12V BUS`: System Voltage
* **Diagnostic Trouble Code (DTC) Scanner:** Reads real SAE J2012 fault codes (e.g. `P0300`, `P0171`, `C0035`) and supports Mode 04 ECU DTC clear command.

### 4. 🎛️ Persistent Bottom Automotive Dock (`BottomAutomotiveDock`)
* Persistent dual-zone temperature steppers (`21.5°C` / `22.0°C`).
* 3-stage seat heater buttons with visual heat indicators.
* Front and rear window defrosters.
* Quick-access application launcher.
* Mini-media player with play/pause and track scrubbing.

### 5. 🎵 Entertainment & Soundstage (`AutomotiveMediaView`)
* 4-track electronic/synthwave automotive playlist.
* **16-band real-time audio spectrum visualizer** dynamically dancing with rhythm.
* Full playback scrubber with elapsed and total duration.
* Audio presets (Dolby Atmos Surround, Studio Neutral, Club Concert).

---

## ⚡ Powered by `appforge`

* **High-Frequency Observables (`.obs`, `Watch`):** 60 FPS gauge updates with zero UI stutter.
* **Context-Free Overlays (`App.dialog`, `App.snackbar`):** Roadside emergency alerts (e.g., Low Tire Pressure) fire directly from sensor loops without `BuildContext`.
* **Crash-Safe POSIX `AppStorage`:** Preserves driver presets, climate targets, and lifetime odometer against vehicle ignition power cutoffs.
* **BiDi & Arabic Engine (`.tr`, Unicode UAX #9 Isolates):** Complete dual dictionaries (`en` and `ar`) with 0ms language toggle.

---

## 🏎️ Production Mock Car Server (Node.js)

AutoForge includes a zero-dependency Node.js mock car server that acts as a real connected vehicle ECU, CAN-bus network, and ELM327 OBD-II adapter.

### Starting the Server
```bash
node server/mock_car_server.js
# Or with npm:
cd server && npm start
```

### Network Interfaces & Protocols
* **ELM327 OBD-II TCP Socket (`0.0.0.0:35000`):**
  * Standard AT Commands (`ATZ`, `ATE0`, `ATSP0`, `ATRV` battery voltage).
  * SAE J1979 Mode 01 PIDs: `01 0C` (RPM), `01 0D` (Speed), `01 05` (Coolant Temp), `01 11` (Throttle %), `01 04` (Engine Load %), `01 2F` (Fuel/Battery SoC %).
  * SAE J1979 Mode 03 & Mode 04: Real-time DTC fault code reading and ECU clearing.
* **HTTP REST & Real-Time SSE CAN Stream (`0.0.0.0:35001`):**
  * `GET  /api/car/state` -> Instant vehicle state snapshot.
  * `GET  /api/car/stream` -> 30 Hz real-time Server-Sent Events (SSE) telemetry broadcast.
  * `POST /api/car/control` -> Directly set vehicle actuators (gear, speed, doors, lids).
  * `POST /api/car/dtc/inject` -> Inject ECU diagnostic fault codes (e.g. `P0420`, `U0100`).
  * `POST /api/car/dtc/clear` -> Clear all diagnostic trouble codes.

### Interactive Terminal HUD & Keyboard Driving
When running `node server/mock_car_server.js` in your terminal, drive the car interactively:
* `[W]` : Accelerate (+8 km/h, increases motor output kW and calculated RPM)
* `[S]` : Brake (-12 km/h, activates regenerative braking)
* `[P] [R] [N] [D]` : Electronic PRND Shifter
* `[1] [2] [3] [4]` : Toggle Front/Rear Doors (FL, FR, RL, RR)
* `[F]` : Toggle Front Trunk (Frunk)
* `[T]` : Toggle Rear Trunk
* `[C]` : Toggle Charge Port Door
* `[L]` : Toggle Central Vehicle Locking
* `[E]` : Inject Check Engine Fault Code (SAE J2012 DTC)
* `[K]` : Clear Diagnostic Trouble Codes
* `[A]` : Toggle Autonomous Auto-Cruise Loop
* `[Q]` : Quit Server

### Connecting the Flutter App
1. Launch the mock server in a terminal: `node server/mock_car_server.js`.
2. In the AutoForge app, open **Diagnostics / OBD-II** (or tap the wrench icon).
3. Tap **Local Mock (127.0.0.1)** and hit **Connect**.
4. The app continuously polls live PIDs and mirrors the car's speed, RPM, battery, doors, and DTC faults in real time!

---

## 🚀 Running Locally

```bash
cd autoforge
flutter run -d macos
```

---

<div align="center">
Crafted by <a href="https://github.com/Dhia-Bechattaoui">Dhia Bechattaoui</a>.
</div>
