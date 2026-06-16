<h1 align="center">🌤️ SkyGlass — Weather & AI Assistant</h1>

<p align="center">
  A premium iOS weather app with a stunning gradient UI and built-in AI weather assistant — powered by real-time data and conversational AI advice.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Swift-5.9-FA7343?style=for-the-badge&logo=swift&logoColor=white" />
  <img src="https://img.shields.io/badge/SwiftUI-5-0070C9?style=for-the-badge&logo=swift&logoColor=white" />
  <img src="https://img.shields.io/badge/iOS-17%2B-black?style=for-the-badge&logo=apple&logoColor=white" />
  <img src="https://img.shields.io/badge/MapKit-integrated-blue?style=for-the-badge&logo=apple&logoColor=white" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" />
</p>

---

## ✨ Features

- 🌡️ **Real-time Weather** — Current conditions, humidity, wind, and UV index
- 📅 **7-day Forecast** — Daily weather outlook with animated icons
- 🗺️ **Place Search** — Search any location globally with MapKit integration
- 🤖 **AI Assistant** — Conversational weather advice chat powered by AI
- 💬 **Chat Bubbles** — Beautiful chat UI for AI interactions
- 📍 **Stored Places** — Save and quickly switch between favourite locations
- 🎨 **Gradient Backgrounds** — Dynamic gradient sky that changes with weather conditions

---

## 🏗️ Architecture (MVVM)

```
GardientExample/
├── Models/
│   ├── WeatherModel.swift
│   ├── LocationModel.swift
│   ├── AssistantMessage.swift
│   └── WeatherAdviceCategory.swift
├── Views/
│   ├── NowView.swift          # Current conditions
│   ├── ForecastView.swift     # 7-day forecast
│   ├── AssistantView.swift    # AI chat interface
│   ├── PlaceMapView.swift     # Map & location picker
│   ├── StoredPlacesView.swift
│   ├── GradientBackground.swift
│   └── ChatBubble.swift
├── ViewModels/
│   ├── WeatherDashboardViewModel.swift
│   └── ChatViewModel.swift
└── Services/
    ├── WeatherService.swift
    └── AssistantService.swift
```

---

## 🚀 Getting Started

### Requirements

- Xcode 15+
- iOS 17+ simulator or device
- OpenWeather API key (free tier)

### Setup

1. Clone the repo
2. Open `GardientExample.xcodeproj` in Xcode
3. Add your API key in `WeatherService.swift`
4. Hit **⌘R** to build and run

---

## 📜 License

MIT © [Sithum Raigamage](https://github.com/SithumRaigamage)
