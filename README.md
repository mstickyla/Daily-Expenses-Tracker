# Daily Expenses Tracker

A Flutter app for recording income and expenses in Philippine pesos. Transactions, budgets, and animation preferences are stored locally on the device; no account or internet connection is required.

## Features

- Add, edit, and delete income or expense transactions with category, date, and optional note.
- Browse history by month, transaction type, and category; swipe to delete and undo.
- Track daily and monthly spending against adjustable budgets.
- Review income, expenses, remaining balance, category breakdown, and a 7-day spending chart.
- Responsive phone and tablet navigation, a light baby-blue Material 3 theme, and optional drifting teal, violet, and blue particle effects.

## Setup and Run

From a terminal in this repository:

```powershell
cd daily_expenses_tracker
flutter pub get
flutter devices
flutter run
```

To target the connected Android tablet explicitly, use its ID shown by `flutter devices`:

```powershell
flutter run -d 15538405B5003867
```

Run checks with:

```powershell
flutter analyze
flutter test
```

## Build APK

```powershell
cd daily_expenses_tracker
flutter build apk
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.