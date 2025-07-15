# Workout Schedule App

A Flutter application for tracking workouts and monitoring fitness progress.

## Features

- **Workout Tracking**: Log exercises, sets, and repetitions
- **Weight Tracking**: Monitor weight changes over time
- **Progress Visualization**: View progress with charts and statistics
- **Customizable Workouts**: Create and customize workout routines
- **Remote Configuration**: Dynamic feature flags and content updates using Firebase Remote Config
- **Over-The-Air Updates**: Seamless app updates without going through the app store

## Getting Started

### Prerequisites

- Flutter SDK 3.7.2 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / VS Code with Flutter extensions
- Firebase account (for Remote Config features)

### Installation

1. Clone the repository
   ```bash
   git clone https://github.com/your-username/workout_schedule.git
   ```

2. Navigate to the project directory
   ```bash
   cd workout_schedule
   ```

3. Install dependencies
   ```bash
   flutter pub get
   ```

4. Set up Firebase (required for Remote Config)
   - Follow the instructions in [FIREBASE_CONFIG.md](FIREBASE_CONFIG.md)

5. Run the app
   ```bash
   flutter run
   ```

## Firebase Remote Config

This app uses Firebase Remote Config to dynamically update features without requiring an app update. This allows for:

- Dynamic workout intensity levels
- Configurable workout duration limits
- Feature flag for advanced features
- Customizable messaging and content

For detailed setup and usage, refer to [FIREBASE_CONFIG.md](FIREBASE_CONFIG.md).

## Project Structure

```
lib/
├── main.dart                      # Entry point
├── firebase_options.dart          # Firebase configuration
├── screens/                       # App screens
│   └── remote_config_demo_screen.dart  # Demo for Remote Config
├── widgets/                       # Reusable UI components
├── models/                        # Data models
├── services/                      # Business logic and API services
│   └── remote_config_service.dart # Firebase Remote Config handling
├── providers/                     # State management
└── tools/                         # Helper scripts
```

## Contributing

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Flutter team for the amazing framework
- Firebase for the Remote Config functionality
- Contributors and open source packages used in this project
