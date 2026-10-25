# 🏎️ AutoForge

<div align="center">

[![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Powered by AppForge](https://img.shields.io/badge/Powered%20by-AppForge%200.0.2-673AB7?logo=dart&logoColor=white)](https://pub.dev/packages/appforge)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Embedded%20Linux%20|%20AGL%20|%20macOS%20|%20Android-green)](https://github.com)

**The Open-Source Digital Cockpit & In-Vehicle Infotainment (IVI) System for Flutter.**  
*Zero-dependency, high-frequency 60+ FPS reactive telemetry, world-class Arabic BiDi support, and crash-resilient storage.*

</div>

---

## 🌟 Overview

Automotive infotainment has historically been hindered by sluggish software, fragmented Tier-1 supplier ecosystems, and fragile architectures that corrupt settings upon sudden ignition cutoff.

Following the footsteps of automakers like **Toyota** and **Lexus** adopting Flutter for in-vehicle displays, **AutoForge** provides a complete, modern open-source digital cockpit and infotainment application.

Built on the **[AppForge](https://pub.dev/packages/appforge)** micro-framework, AutoForge demonstrates how modern mobile and embedded development practices deliver an ultra-responsive, smartphone-like experience on in-car display screens.

---

## 🏛️ System Architecture

```text
┌────────────────────────────────────────────────────────────────────────┐
│                        AutoForge Master Shell                          │
│   [READY Indicator]  [Live Clock]  [24°C Outside]  [LTE/5G]  [BiDi AR] │
└────────────────────────────────────────────────────────────────────────┘
  │                                                                     │
  ├── 🚀 Instrument Cluster: 60+ FPS Radial Speedometer & ADAS 3D Lane  │
  ├── 🗺️ Navigation: Turn-by-Turn Guidance, Range & AppShimmer Loading  │
  ├── ❄️ Climate HVAC: Dual-Zone Touch Pods (>76dp) & Fan Step Control │
  ├── 🎵 Media Player: Bluetooth Hi-Fi Transport & Rotary Volume Dial   │
  └── ⚙️ Diagnostics: Real-Time TPMS PSI Map & AppStorage Profile Cache │
                                    ▲
                                    │ CAN-Bus / OBD-II Telemetry
┌───────────────────────────────────┴────────────────────────────────────┐
│                    AppForge Zero-Dependency Core                       │
│  • Micro-Reactive (.obs, Watch)    • Context-Free Overlays (Dialog)    │
│  • BiDi Unicode UAX #9 Engine      • Crash-Safe POSIX AppStorage       │
│  • Responsive Geometry (.w, .h)    • Dynamic Day/Night Theme Tokens    │
└────────────────────────────────────────────────────────────────────────┘
```

---

## ⚡ How AutoForge Utilizes `appforge`

| `appforge` Feature | Automotive Problem Solved | AutoForge Implementation |
| :--- | :--- | :--- |
| **Micro-Reactive (`.obs`, `Watch`)** | Gauge stutters caused by whole-tree rebuilds at 60 Hz. | `speed.value` and `powerKw.value` stream at 60 FPS using surgical widget rebuilding. |
| **Context-Free Overlays** | Emergency warnings (e.g. Low Tire Pressure) fire from background sensor loops without `BuildContext`. | Background hardware listener triggers `App.dialog()` and `App.snackbar()` instantly. |
| **BiDi & Arabic Engine** | Broken RTL punctuation and inverted road numbers in Middle Eastern automotive clusters. | Zero-glitch Arabic translations with Unicode UAX #9 directional isolation and 0ms hot-swapping. |
| **POSIX Atomic `AppStorage`** | Sudden battery power cutoff corrupts flash storage during ignition off. | Atomic persistence ensures lifetime odometer and driver presets are never corrupted. |
| **Smart `AppShimmer`** | Jarring layout pops while recalculating EV routes or loading map tiles. | Adaptive GPU-accelerated skeleton wireframes sweep seamlessly while data resolves. |
| **Responsive Scaler (`.w`, `.h`, `.sp`, `.r`)** | Car displays range from 1280x720 (16:9) to 1920x720 ultrawide aspect ratios. | Proportional scaling preserves driver safety touch targets (> 76dp) across any vehicle screen. |

---

## 📱 Feature Modules

### 1. 🚀 Instrument Cluster
- **Radial Speedometer (`SpeedometerGauge`):** CustomPainter dial with 270-degree sweep, dynamic glow needle, and high-visibility digital readout.
- **Power & Regen Meter (`PowerMeterGauge`):** Green regenerative braking recapture dial, motor power output in kW, and real-time battery State of Charge (SoC).
- **ADAS 3D Lane Assist (`AdasLaneView`):** Perspective vanishing-point road view with animated lane dash markers and gear selector (P, R, N, D, S).
- **Live Drive Simulation:** Interactive accelerator/brake simulation with highway cruising physics.

### 2. 🗺️ Navigation & EV Trip Computer
- Turn-by-turn maneuver banner ("In 800m, take Exit 14 towards Downtown").
- Arabic pluralization ("١٤ دقيقة متبقية" / "14 min remaining").
- EV fast-charger availability along the route.
- Interactive route recalculation powered by `AppShimmer`.

### 3. ❄️ Dual-Zone Climate Control (HVAC)
- Independent driver and passenger temperature control pods.
- Large tactile increment/decrement buttons (> 76dp) for road vibration tolerance.
- Multi-stage seat warmer controls (Off, Low, Medium, High).
- 5-step fan speed selector and front/rear window defrosters.

### 4. 🎵 Media & Entertainment
- Glowing album artwork with ambient neon drop-shadow.
- Large transport buttons (Play/Pause, Skip) and scrub timeline.
- Rotary-style volume slider with Bluetooth audio indicator.

### 5. ⚙️ Diagnostics & TPMS Monitor
- Top-down vehicle silhouette displaying real-time pressure (PSI) for all four tires.
- "Trigger Low Pressure Warning" button to test context-free roadside alert modals.
- Motor temperature, inverter status, and battery health telemetry.
- "Save Driver Profile" button writing directly to crash-safe `AppStorage`.

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev) (v3.10+ or v3.47+)
- Dart 3.0+

### Clone & Run
```bash
# Clone the repository
git clone https://github.com/Dhia-Bechattaoui/autoforge.git
cd autoforge

# Install dependencies (AppForge is the only core dependency)
flutter pub get

# Run on macOS, Linux, or Windows in automotive landscape mode
flutter run -d macos
```

### Run Tests
```bash
flutter test
```

### Audit & Clean Assets
```bash
# Prune orphan translations and dead assets using the AppForge cleaner
dart run appforge:clean
```

---

## 🛠️ Deploying to Embedded Automotive Displays

AutoForge can be deployed directly onto vehicle head units and prototyping boards (e.g., Raspberry Pi 4/5, NXP i.MX8, Renesas R-Car):

1. **Automotive Grade Linux (AGL):** Include via the [`meta-flutter`](https://github.com/meta-flutter/meta-flutter) Yocto layer.
2. **Wayland Embedder:** Pair with Toyota's open-source [`toyota-connected/ivi-homescreen`](https://github.com/toyota-connected/ivi-homescreen) C++ Wayland compositor.
3. **Android Automotive OS (AAOS):** Compile as a native automotive Android system application.

---

## 📄 License

Distributed under the MIT License. See [LICENSE](LICENSE) for details.

---

<div align="center">
Crafted with ❤️ by <a href="https://github.com/Dhia-Bechattaoui">Dhia Bechattaoui</a> using <b>AppForge</b>.
</div>
