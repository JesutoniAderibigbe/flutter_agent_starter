# agent_test

A Flutter application scaffolded with [`flutter_arch_cli`](https://pub.dev/packages/flutter_arch_cli), following Clean Architecture principles with Riverpod state management.

## Tech stack

| Concern | Package |
|---|---|
| State management | `flutter_riverpod` + `riverpod_generator` |
| Immutable state | `freezed` |
| Networking | `dio` |
| Local storage | `shared_preferences` |
| Linting | `very_good_analysis` |
| Theming | Material 3, light + dark |

## Architecture

The project follows **Clean Architecture**. Each feature is split into three layers:

```
lib/features/<feature>/
├── data/           # datasources, models (fromJson/toJson), repository impls
├── domain/         # entities (pure Dart), abstract repositories, usecases
└── presentation/   # pages, widgets, Riverpod providers
```

Dependency flow: `presentation → domain ← data`. The presentation layer never imports from `data/` directly — it always goes through the abstract repository in `domain/`.

Shared infrastructure lives in `lib/core/`:

```
lib/core/
├── network/        # DioClient with LoggerInterceptor and AuthInterceptor
├── storage/        # PreferencesService wrapper
├── theme/          # AppTheme (light + dark), AppColors
├── constants/      # AppAssets
└── errors/         # exceptions and failures
```

## Getting started

```bash
# Install dependencies
flutter pub get

# Run code generation (required after modifying @riverpod / @freezed annotated files)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

## Development commands

```bash
flutter test                                                        # run tests
flutter analyze                                                     # lint and static analysis
dart run build_runner watch --delete-conflicting-outputs            # codegen watch mode
```

## Adding a feature

1. Create the folder structure under `lib/features/<feature>/` with `data/`, `domain/`, and `presentation/` subdirectories.
2. Define the entity in `domain/entities/` (pure Dart, no Flutter imports).
3. Define the abstract repository contract in `domain/repositories/`.
4. Define usecases in `domain/usecases/` (one class per usecase).
5. Implement the data layer: model, datasource, repository implementation.
6. Build Riverpod state in `presentation/providers/`.
7. Build the page and widgets in `presentation/pages/` and `presentation/widgets/`.
8. Mirror the structure in `test/features/<feature>/`.

## State management pattern

State classes use `@freezed`:

```dart
@freezed
class OrderState with _$OrderState {
  const factory OrderState({
    @Default(false) bool isLoading,
    @Default(<Order>[]) List<Order> orders,
    String? error,
  }) = _OrderState;
}
```

Notifiers use `@riverpod`:

```dart
@riverpod
class Orders extends _$Orders {
  @override
  OrderState build() => const OrderState();
}
```

Consume in widgets via `ConsumerWidget`:

```dart
class OrdersPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ordersProvider);
    return ...;
  }
}
```

## Networking

Use `DioClient` from `lib/core/network/dio_client.dart` for all HTTP calls — never instantiate `Dio` directly in features. Set the auth token via `authInterceptor.token = 'your_token'`.

## Assets

Asset paths are centralized in `AppAssets` (`lib/core/constants/app_assets.dart`). Never hardcode asset paths in widgets.

| Folder | Contents |
|---|---|
| `assets/images/` | PNG, JPG, WebP |
| `assets/icons/` | SVG and small UI icons |
| `assets/animations/` | Lottie and Rive files |
| `assets/translations/` | Localization JSON |
| `assets/fonts/` | TTF / OTF (requires manual `pubspec.yaml` registration) |

## Hard rules

- Never import from `data/` in `presentation/` — cross the boundary via the abstract domain repository.
- Never hardcode asset paths — use `AppAssets` constants.
- Do not introduce a second state management library.
- Do not commit generated files (`.g.dart`, `.freezed.dart`).
- Do not weaken lint rules to silence warnings — fix the underlying issue.
- Do not import across feature boundaries — shared code belongs in `lib/core/`.
