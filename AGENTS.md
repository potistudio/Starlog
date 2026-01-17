# AGENTS.md

## Project Overview
Project Name: StarLog (MVP)
Description: A minimalist life-logging app where users review their daily events and overall day using star ratings.
Platform: Flutter (Android/iOS)

## Tech Stack & Libraries
- **Flutter:** Latest Stable
- **Language:** Dart
- **State Management:** Riverpod (using `flutter_riverpod` / `hooks_riverpod`)
- **Database:** Drift (SQLite) with `drift_flutter`
- **UI:** flutter_rating_bar, flutter_hooks, gap
- **Routing:** Navigator (simpler for MVP)

## Data Schema (Drift)
The core data model is `ReviewLogs` table.

```dart
enum ReviewType {
  overall, // Mandatory: One per day
  event,   // Optional: Specific events
  health,  // Optional: Physical condition
  mental   // Optional: Mental state
}

class ReviewLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get rating => real()();
  IntColumn get type => intEnum<ReviewType>()();
  TextColumn get title => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get dateKey => text()(); // YYYY-MM-DD format
}
```

## Architecture & File Structure
Layer-first structure:

```
lib/
├── main.dart
├── data/
│   └── database.dart      # Drift database & tables
├── logic/
│   └── review_notifier.dart  # Riverpod Providers
└── ui/
    ├── common/            # Shared widgets (StarRating, etc.)
    ├── home/              # Timeline screen
    └── input/             # Input BottomSheet
```

## Coding Rules

### Riverpod
- Use `AsyncNotifier` for fetching logs.
- Database instance is provided via `databaseProvider`.

### Drift
- All DB logic is inside `AppDatabase` class.
- Use `.g.dart` generated code.

### Logic
- Ensure only ONE `ReviewType.overall` exists per day (upsert logic).
- `overall` rating acts as the "Summary of the day".

### UI/UX
- Prioritize function over animation for MVP.
- Use a Dark Theme base (Space/Star concept).
- Star ratings should support 0.5 increments.

## Implementation Steps (Completed)
1. ✅ Setup Flutter & Drift
2. ✅ Implement ReviewLogs table and AppDatabase
3. ✅ Create Riverpod providers
4. ✅ Create the InputBottomSheet
5. ✅ Create the HomeScreen with Daily Overall card and event list