# LiveLong Fit - Restaurant App

A Flutter app built for the LiveLong Fit interview task. It lists restaurants, supports search with debounce, pagination, and shows a detailed view for each restaurant.

## Screenshots

> Add your screenshots here after building the APK.

## Environment Specs

| Tool | Version |
|---|---|
| Flutter SDK | 3.x.x |
| Dart SDK | 3.x.x |
| Gradle | 8.x |
| Android Gradle Plugin | 8.x |
| JDK | 21 |
| Min SDK | 23 |
| Target SDK | 34 |
| Build Variant | release |

## Features

- **Restaurant List**: Fetches restaurants from the search API and shows them in a scrollable list
- **Search with Debounce**: 500ms debounce on search so we don't spam the API while the user types
- **Pagination**: Lazy loads more restaurants as you scroll down (20 per page)
- **Restaurant Detail**: Tapping a card navigates to the detail screen which fetches full info
- **Hero Animation**: Smooth image transition between list and detail screen
- **Error Handling**: Shows a user-friendly error screen with a retry button if anything goes wrong
- **Material 3**: Full Material 3 theming with dynamic color
- **Responsive Layout**: Uses LayoutBuilder to show a side-by-side layout on wider screens

## Project Structure

```
lib/
├── main.dart
├── core/
│   ├── api_client.dart        # HttpClient wrapper for API calls
│   ├── exception_handler.dart # Custom exceptions + readable messages
│   └── app_config.dart        # InheritedWidget for shared config + headers
├── models/
│   ├── restaurant.dart        # Model for list items
│   └── restaurant_detail.dart # Detailed model + menu categories
├── screens/
│   ├── restaurant_list_screen.dart  # Search + list + pagination
│   └── restaurant_detail_screen.dart # Detail view
└── widgets/
    ├── restaurant_card.dart   # Card with shimmer loading
    └── error_fallback.dart    # Reusable error + retry widget
```

## How to Run

```bash
# get dependencies
flutter pub get

# run in debug
flutter run

# build release APK
flutter build apk --release
```

## Notes

- No external HTTP packages — uses `dart:io`'s `HttpClient` as required
- No `json_serializable` — all JSON parsing is done manually with `dart:convert`
- State management uses `StatefulWidget` + `setState` + `InheritedWidget`
- Navigation uses `Navigator.push`
