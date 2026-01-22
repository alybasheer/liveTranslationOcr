# TransVision

Live Translation Mobile Application with AR Glasses Integration

---

## Description

TransVision is a mobile application developed to provide **real-time language translation** by connecting with **AR glasses**. The frontend is responsible for capturing live input, processing translations, and displaying translated text seamlessly on both the mobile screen and connected AR devices. The application focuses on usability, low latency, and scalability for real-world translation scenarios.

---

## Frontend Scope

* User interface for live translation
* AR glasses connection and status handling
* Real-time translation display
* Language and display settings

---

## Technologies Used

* **Flutter** – Cross-platform frontend framework
* **Dart** – Programming language
* **Google ML Kit** – Text recognition and translation
* **AR Glasses SDK** – Device communication
* **REST APIs** – Translation and backend services

---

## Project Structure

```
lib/
├── core/          # Themes, constants, utilities
├── features/      # Translation, AR connection, settings
├── services/      # ML Kit & API services
├── widgets/       # Reusable UI components
└── main.dart      # Application entry point
```

---

## Installation

```bash
flutter pub get
flutter run
```

---

## Requirements

* Flutter SDK (stable)
* Android device or emulator
* Supported AR glasses

---

## Academic Note

This project is developed for **academic and experimental purposes** to explore real-time translation combined with augmented reality technologies.

---

## Author

Frontend Development – **Ali Basheer**

---

## License

Academic use only
