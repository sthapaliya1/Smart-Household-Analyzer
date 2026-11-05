# 🌿 EcoPulse — Smart Household Energy Analyzer

**Smarter Energy. Better Living.**

EcoPulse is a cross-platform household energy monitoring and analysis application built using **Flutter and Dart**. It is designed to help users understand electricity consumption, explore historical energy usage, and make more informed decisions about household energy management.

The application combines interactive data visualization, Firebase Authentication, and a planned machine learning forecasting system to provide an accessible and user-friendly energy analysis experience.

---

## ✨ Key Features

### 🔐 1. Firebase Authentication

- User registration using email and password
- Secure sign-in and sign-out functionality
- Input validation and authentication error messages
- Authentication state management using Firebase
- Automatic routing between authentication and application screens

### 🏠 2. Energy Dashboard

- Centralized dashboard for household energy information
- Quick access to the application's main features
- Clean and responsive Flutter interface
- Intuitive navigation between screens

### ⚡ 3. Energy Breakdown

- Visual overview of household energy consumption
- Consumption categories such as:
  - Kitchen
  - Laundry
  - HVAC
  - Lighting
  - Other
- Helps users understand how electricity usage is distributed across household activities

### 📊 4. Usage History

Explore household energy consumption across four selectable time ranges:

- **1 Hour**
- **24 Hours**
- **7 Days**
- **30 Days**

Features include:

- Interactive line charts using `fl_chart`
- Total energy consumption
- Average energy consumption per displayed interval
- Highest and lowest energy consumption
- Historical readings based on the selected interval
- Date-selection interface

> **Development note:** The current Usage History interface uses sample data for demonstration. Integration with actual household electricity measurements is in progress.

### 🤖 5. Energy Prediction — In Development

EcoPulse is being designed to incorporate a **Long Short-Term Memory (LSTM)** neural network for time-series energy forecasting.

Planned capabilities include:

- Predicting future household electricity consumption
- Forecast selection for 1 hour, 24 hours, 7 days, and 30 days
- Visualization of predicted energy usage
- Integration of a Python-based machine learning backend with Flutter

Forecasting capabilities will be validated through model training and evaluation before deployment.

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | User interface and application logic |
| Firebase Authentication | User registration and authentication |
| fl_chart | Interactive energy usage visualization |
| Python | Dataset processing and machine learning |
| LSTM | Planned time-series energy forecasting |
| Git & GitHub | Version control and team collaboration |
| VS Code | Development environment |

---

## 📂 Project Structure

```text
smart_household_analyzer/
│
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   │
│   ├── controller/
│   │   ├── auth_controller.dart
│   │   ├── signinscreen_controller.dart
│   │   └── createaccount_controller.dart
│   │
│   ├── model/
│   │   ├── signin_model.dart
│   │   └── createaccount_model.dart
│   │
│   └── view/
│       ├── startdispatcher.dart
│       ├── signin_screen.dart
│       ├── createaccount_screen.dart
│       ├── show_snackbar.dart
│       ├── welcomescreen.dart
│       ├── dashboardscreen.dart
│       ├── energybreakdownscreen.dart
│       ├── usagehistoryscreen.dart
│       └── predictionscreen.dart
│
├── android/
├── ios/
├── web/
├── macos/
├── windows/
├── pubspec.yaml
└── README.md
```

*The structure above represents the planned integrated application. Platform directories and generated configuration files depend on the local Flutter setup.*

---

## 📈 Dataset

EcoPulse uses the **Individual Household Electric Power Consumption** dataset from the UCI Machine Learning Repository as the basis for historical energy analysis and machine learning development.

**Dataset details:**

- Source: UCI Machine Learning Repository
- Time period: December 2006 – November 2010
- Frequency: Minute-level measurements
- Domain: Household electricity consumption

Important attributes include:

| Attribute | Description |
|---|---|
| Global Active Power | Household active power consumption (kW) |
| Global Reactive Power | Household reactive power consumption |
| Voltage | Voltage measurements |
| Global Intensity | Household current intensity |
| Sub-metering 1 | Kitchen-related sub-metered energy |
| Sub-metering 2 | Laundry-related sub-metered energy |
| Sub-metering 3 | Electric water-heater and air-conditioning-related sub-metered energy |

**Dataset source:** [UCI Household Electric Power Consumption](https://archive.ics.uci.edu/dataset/235/individual+household+electric+power+consumption)

The dataset will support the development of historical consumption analysis and future energy forecasting.

---

## 🚀 Getting Started

### Prerequisites

Make sure the following are available:

- Flutter SDK and Dart
- Visual Studio Code or Android Studio
- Git
- A supported Flutter device, emulator, or web browser
- Access to the team's Firebase project

### 1. Clone the Repository

```bash
git clone https://github.com/sthapaliya1/Smart-Household-Analyzer.git
```

### 2. Navigate to the Project

```bash
cd Smart-Household-Analyzer
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

EcoPulse uses Firebase Authentication for user registration and login.

If Firebase has not yet been configured for your development environment, install the Firebase CLI and FlutterFire CLI, authenticate with Firebase, and run:

```bash
flutterfire configure
```

Select the team's authorized Firebase project and the platforms you plan to use.

Make sure the **Email/Password** provider is enabled under Firebase Console → Authentication → Sign-in method.

### 5. Run the Application

To run the Flutter web application:

```bash
flutter run -d chrome
```

To run on another connected device:

```bash
flutter run
```

---

## 🔄 Application Workflow

```text
Launch EcoPulse
       |
       v
Firebase Authentication Check
       |
       +---- Not Authenticated
       |          |
       |          v
       |     Sign In / Sign Up
       |          |
       |          v
       |     Firebase Authentication
       |
       +---- Authenticated
                  |
                  v
            Welcome Screen
                  |
         +--------+--------+
         |        |        |
         v        v        v
     Dashboard  Breakdown  Usage History
                  |
                  v
           Energy Prediction
             (In Development)
```

---

## 🤝 Team Collaboration

EcoPulse is a collaborative academic software development project.

The team uses GitHub for version control, feature development, code reviews, and integration.

### Recommended Contribution Workflow

1. Clone the repository.
2. Pull the latest changes from `main`.
3. Create a branch for your feature.
4. Implement and test your changes.
5. Commit and push your branch.
6. Create a Pull Request.
7. Review and merge approved changes into `main`.

Example:

```bash
git switch main
git pull origin main
git switch -c feature/your-feature
```

After implementing your feature:

```bash
git add .
git commit -m "Add new feature"
git push -u origin feature/your-feature
```

Open a Pull Request on GitHub to request a merge.

---

## 🗺️ Development Roadmap

- [x] Create the Flutter application structure
- [x] Design the Welcome and core energy analysis screens
- [x] Implement selectable historical time ranges
- [x] Add interactive energy consumption charts using sample data
- [x] Add Firebase Authentication integration code
- [ ] Complete end-to-end Firebase authentication testing
- [ ] Connect actual household energy data to Usage History
- [ ] Train and evaluate the LSTM forecasting model
- [ ] Integrate the machine learning backend with Flutter
- [ ] Validate forecasts for multiple time horizons
- [ ] Improve UI responsiveness and automated testing
- [ ] Prepare the final application demonstration

---

## 🎯 Project Objectives

EcoPulse aims to:

- Provide a user-friendly interface for household energy analysis.
- Help users visualize and better understand their electricity consumption.
- Support historical usage comparisons across different time ranges.
- Explore machine learning approaches for forecasting future energy demand.
- Encourage more informed household energy management decisions.

---

## 📌 Project Status

**Status: Active Development**

The Flutter application interface and Firebase Authentication code are implemented as part of the ongoing integration work. Real household dataset integration, LSTM-based forecasting, and full system testing remain under development.

This project is being developed as part of a university Mobile Apps Programming course.

---

## 📄 License

No open-source license has been specified. Reuse and distribution are subject to the repository owner's permissions.

---

### 🌿 EcoPulse

**Smarter Energy. Better Living.**

*Making household energy information easier to understand through mobile technology, data visualization, and machine learning.*
