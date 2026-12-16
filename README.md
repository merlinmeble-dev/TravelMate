# TravelMate – Travel Planner Application

## Project Overview

TravelMate is a cross-platform travel planning application developed using Flutter and Dart. It allows users to organise trips, schedule activities and manage travel plans through a user-friendly interface.

## Features

- Create, view, edit and delete trips.
- Add, edit and delete travel activities.
- Mark activities as completed.
- Validate trip and activity dates.
- Save and retrieve data using local storage.

## Technologies Used

- Flutter
- Dart
- SharedPreferences
- FlutLab
- Visual Studio Code
- GitHub

## Testing

The application was developed using an iterative testing approach, including unit, acceptance and regression testing.

### Automated Unit Test Results

| Test ID | Description | Result |
|---|---|---|
| TC004 | Invalid date validation | Pass |
| TC012 | Activity data conversion | Pass |

Both automated unit tests passed successfully.

## Running the Application

Flutter SDK is required to run the application locally.

Navigate to the TRAVEL_MATE folder and execute:

```bash
flutter pub get
flutter run
```

To execute automated tests:

```bash
flutter test
```

## Academic Project

Developed as part of the Cross Platform Programming – Assessment 2 module.

Module Code: DP5MD023

## Future Improvements

- Cloud-based data synchronisation.
- User authentication.
- Travel and weather API integration.
- Additional cross-platform testing.
