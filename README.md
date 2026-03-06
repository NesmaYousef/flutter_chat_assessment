# Flutter Chat Productionization Assessment

A production-ready Flutter chat application featuring real-time message simulation, local persistence, and a rich set of message types.

## App Preview

<p align="center">
  <img src="assets/screenshots/chat_assessment_showcase.png" width="100%" alt="App Preview" />
</p>

## Key Features

- **Real-time Synchronization**: Integrated with a `MessageProducer` simulator that generates messages and reactions.
- **Message Types**:
  - **Text Messages**: Typography-focused responsive bubbles.
  - **Image & Gallery**: Multi-image support with caching.
  - **Video Player**: Inline and modal video playback.
  - **Voice Notes**: Waveform UI with playback controls.
  - **Location Sharing**: Map integration for viewing and navigation.
  - **Polls**: Multi-option voting with real-time updates.
- **Modal Media Preview**:
  - Curved card-based layout with rounded corners.
  - Slide and fade transitions.
  - Vertical drag gesture for dismissal.
  - Pinch-to-zoom for images.
- **State Management**: Implemented with **BLoC (Cubit)** for state predictability and separation of concerns.
- **Persistence**: **Hive** used for message storage and offline capability.
- **Performance**: Optimized for high-frequency message streams and large histories using `const` constructors.

## Technical Architecture

- **Logic Layer**: `flutter_bloc` (Cubit) manages the message stream and UI state.
- **Data Layer**: Repository pattern with `LocalChatRepository` using `Hive`.
- **Media Hosting**: Supports simulated network media and local assets.

### Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` | State management and event-driven logic |
| `hive` / `hive_flutter` | Lightweight local database for persistence |
| `cached_network_image` | Image loading, caching, and placeholder management |
| `video_player` | Local and remote video playback |
| `audioplayers` | Audio playback and management for voice notes |
| `url_launcher` | External app integration for maps and links |
| `intl` | Date and time formatting |
| `uuid` | Globally unique identifier generation |

## Quick Start

### 1. Project Initialization
```bash
chmod +x setup.sh
./setup.sh
flutter run
```

### 2. Manual Setup
```bash
# Install dependencies
flutter pub get

# Generate adapters and models
flutter pub run build_runner build --delete-conflicting-outputs

# Configure assets and splash screen
dart run flutter_native_splash:create

# Launch
flutter run
```

## Requirements
See [TASK.md](TASK.md) for the original project brief.

---
*Flutter Chat Assessment.*
