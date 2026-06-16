# StudyFlip 📱🔄

A premium production-grade **Flashcard Quiz Application** designed for active memorization, learning, and self-assessment. Developed as **Task 1** for the **CodeAlpha App Development Internship**.

StudyFlip is built with a sleek, minimalist Material 3 design, physics-based 3D card-flip rotations, and an offline-first architecture utilizing Hive for fast local database synchronization.

---

## 🌟 Features

### Core Features (Internship Task 1)
- **Interactive Flashcards**: Cards display questions on the front and answers on the back with a fluid 3D flip animation.
- **Previous & Next Navigation**: Simple and intuitive controls to flip and swipe between cards in a deck.
- **Full CRUD Operations**: Users can **Add** new cards, **Edit** details, and **Delete** flashcards with complete database sync.
- **Minimal Modern UI**: Responsive card grid layouts, soft lighting, and rounded cards.

### Advanced Features
- **Categorization**: Group study materials into custom color-coded categories with customizable icons (e.g. Science, Programming, Languages).
- **Search System**: Instantly filter cards across question and answer texts.
- **Progress Tracking**: Real-time study progression metrics (e.g., "Card 3 of 10") with custom progress bar indicators.
- **Favorites / Starred Cards**: Mark cards as favorites for quick access or filter down to review starred items exclusively.
- **Dynamic Stats Board**: A dashboard showing total cards count and favorite counters.
- **Theme customisation**: Full Dark Mode and Light Mode support with persistent choices saved to local storage.
- **Offline-First Functionality**: All data is stored locally in Hive boxes. No internet access needed.
- **Confirmation dialogs & Snackbars**: Interactive warning prompts before deletions and snackbar success alerts.

---

## 🛠️ Tech Stack & Architecture

- **Framework**: [Flutter](https://flutter.dev) (Latest Stable)
- **Local Database**: [Hive](https://pub.dev/packages/hive) & [Hive Flutter](https://pub.dev/packages/hive_flutter)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Animations**: [Flutter Animate](https://pub.dev/packages/flutter_animate) & [Staggered Animations](https://pub.dev/packages/flutter_staggered_animations)
- **Typography**: [Google Fonts (Outfit)](https://pub.dev/packages/google_fonts)

### Scalable Folder Structure
The project is built using a clean, modular folder layout:

```text
lib/
│
├── core/
│   ├── constants/    # App Colors and String Constants
│   ├── theme/        # Material 3 Light/Dark ThemeData
│   ├── utils/        # Common utilities
│   └── services/     # Hive Database Initialization & Seeding
│
├── data/
│   ├── models/       # Hive Serialization Models (Flashcard, Category, Settings)
│   └── repositories/ # Data repository layer (if needed)
│
├── providers/        # State Controllers (FlashcardProvider, ThemeProvider, OnboardingProvider)
│
├── screens/          # App UI Screens
│   ├── splash/       # Entrance brand animations
│   ├── onboarding/   # Introduction slider walkthrough
│   ├── home/         # Dashboard, search, categories, list of cards
│   ├── flashcard/    # Detail View, 3D swiping deck, study progress
│   ├── add_edit/     # Card Form inputs & validators
│   └── settings/     # Switch theme, db reset
│
├── widgets/          # Shared components (Flip card, Stat cards, Empty state placeholder)
│
├── routes/           # Animated slide/fade transitions manager
│
└── main.dart         # Entrypoint
```

---

## 🚀 Installation & Setup

Follow these simple steps to set up and run StudyFlip locally:

### 1. Prerequisites
Ensure you have the Flutter SDK installed on your system. Run `flutter doctor` to check configurations.

### 2. Clone the Repository
```bash
git clone <repository_url>
cd study_flip
```

### 3. Get Dependencies
Run flutter pub get to fetch required library packages:
```bash
flutter pub get
```

### 4. Code Generation (Hive Adapters)
Regenerate type adapter classes for data models:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 5. Run the Application
Run the project in debug mode on your connected emulator or device:
```bash
flutter run
```

---

## 📸 Core Screen Layouts

1. **Splash Screen**: Animated branding scale loader that redirects dynamically depending on setup progress.
2. **Onboarding**: Intro pages that explain active recall benefits with dot progression controls.
3. **Home Screen**: Features a quick search bar, horizontal category filter chips, count stats, and a list of cards with CRUD controls.
4. **Flashcard Detail**: PageView layout supporting swiping, Y-axis 3D flipping, and bottom navigation.
5. **Add/Edit Screen**: Clean Material inputs, dropdown selections, and inline category creation sheet triggers.
6. **Settings Screen**: Theme toggling, stats details, CodeAlpha credits, and total database resets.
