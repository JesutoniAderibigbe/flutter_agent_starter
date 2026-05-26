# Project context for AI coding agents

This file provides context about the codebase for AI coding assistants (Claude Code, Cursor, Windsurf, Copilot, and others). Read this before making changes so you produce code that matches the project's conventions.

## Project summary

- **Name:** agent_test
- **Organization:** com.agenttest
- **Architecture:** Clean Architecture (data / domain / presentation layers per feature)
- **State management:** Riverpod with code generation (riverpod_generator + freezed)
- **Storage:** shared_preferences
- **Networking:** dio with logger and auth interceptors
- **Theming:** Material 3, light and dark themes from a seed color
- **Linting:** very_good_analysis with project overrides

Scaffolded with [`flutter_arch_cli`](https://pub.dev/packages/flutter_arch_cli).

## Architecture conventions

This project uses **Clean Architecture**. Each feature is split into three layers:

- **`data/`** — datasources (remote/local), models (with `fromJson`/`toJson`), and repository implementations. This layer depends on the domain layer.
- **`domain/`** — entities (pure Dart, no Flutter imports), abstract repository contracts, and usecases. This layer has no dependencies on data or presentation.
- **`presentation/`** — pages, widgets, and state management. Depends on domain (and through it, indirectly, data via DI).

The flow of dependencies is always **presentation → domain ← data**. Domain is the stable core. Never import from `data/` in `presentation/`; go through the abstract repository in `domain/`.

Shared infrastructure (network client, storage, theme, errors) lives in `lib/core/`.


## State management conventions

This project uses **Riverpod with code generation** (`riverpod_generator` + `freezed`).

State classes are immutable, generated with `@freezed`:

```dart
@freezed
class SampleState with _$SampleState {
  const factory SampleState({
    @Default(false) bool isLoading,
    @Default(<String>[]) List<String> items,
    String? error,
  }) = _SampleState;
}
```

Notifiers use the `@riverpod` annotation. The class name (e.g. `Sample`) becomes the provider name (`sampleProvider`):

```dart
@riverpod
class Sample extends _$Sample {
  @override
  SampleState build() => const SampleState();

  Future<void> loadSamples() async { ... }
}
```

After changing any annotated file, run codegen: `dart run build_runner build --delete-conflicting-outputs`.

Consume providers in widgets via `ConsumerWidget` or `Consumer`:

```dart
class SamplePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sampleProvider);
    return ...;
  }
}
```

To trigger actions: `ref.read(sampleProvider.notifier).loadSamples()`.


## Adding a new feature

To add a feature called `orders`:

1. Create the folder structure:
lib/features/orders/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
├── pages/
├── widgets/
└── providers/
2. Define the entity in `domain/entities/order.dart` (pure Dart, no Flutter imports)
3. Define the abstract repository in `domain/repositories/order_repository.dart`
4. Define usecases in `domain/usecases/` (one class per usecase)
5. Implement the data layer (model extending the entity, datasource, repository implementation)
6. Build the Riverpod state management in `presentation/providers/`
7. Build the page and any feature-specific widgets in `presentation/pages/` and `presentation/widgets/`
8. Mirror the structure in `test/features/orders/`


## Networking

HTTP is handled by `DioClient` at `lib/core/network/dio_client.dart`. Use it everywhere — do not instantiate `Dio` directly in features.

Two interceptors are configured:
- **`LoggerInterceptor`** — prints requests/responses in debug builds only
- **`AuthInterceptor`** — attaches a Bearer token to outgoing requests; hook for handling 401 responses (token refresh, sign-out)

To set the auth token: `authInterceptor.token = 'your_token'`. Wire this up wherever you handle login/session.

When adding a new endpoint, write a typed method in your feature's repository that calls `DioClient`'s `get`/`post`/`put`/`delete` methods. Do not put HTTP calls directly in providers/blocs.


## Storage

Storage services live in `lib/core/storage/`. Use these wrappers — do not call the underlying packages directly from features.

- **`PreferencesService`** (`shared_preferences`) — simple key-value, good for user settings and feature flags. Get an instance via `PreferencesService.init()`.


## Theming

Themes live in `lib/core/theme/`. The seed color in `AppColors.primary` drives the entire palette via `ColorScheme.fromSeed`. To rebrand, change the seed.

Light and dark themes are both wired into `MaterialApp` in `main.dart` with `themeMode: ThemeMode.system`, so the app respects the user's OS preference automatically.

Use `Theme.of(context).colorScheme` in widgets — never hardcode colors.


## Assets

Asset paths are centralized in `lib/core/constants/app_assets.dart`. **Never hardcode an asset path** in a widget — always reference it via an `AppAssets` constant. When you add a new asset:

1. Drop the file into the appropriate `assets/` subfolder
2. Add a typed constant in `AppAssets`
3. Use the constant in your widget

Asset subfolders:
- `assets/images/` — PNG, JPG, WebP (auto-registered in pubspec)
- `assets/icons/` — SVG and small UI icons (auto-registered)
- `assets/animations/` — Lottie and Rive files (auto-registered)
- `assets/translations/` — localization JSON (auto-registered)
- `assets/fonts/` — TTF and OTF font files (require manual pubspec `fonts:` registration)

## Running and building

```bash
flutter pub get          # install dependencies
flutter run              # run the app
flutter test             # run tests
flutter analyze          # check lint and analyzer issues
dart run build_runner build --delete-conflicting-outputs   # run codegen
dart run build_runner watch --delete-conflicting-outputs   # watch mode
```

## Hard rules

These are non-negotiable for keeping the codebase consistent. Do not violate them without an explicit instruction from the user.

- **Do not bypass the architecture.** Do not import from `data/` in `presentation/`. Cross the boundary via the abstract repository in `domain/`.
- **Do not hardcode asset paths.** Use `AppAssets` constants.
- **Do not introduce a new state management library.** This project uses Riverpod; if you genuinely need a different approach for one feature, discuss it with the user first.
- **Do not commit `.g.dart`, `.freezed.dart`, or other generated files.** They are gitignored. Run codegen instead.
- **Do not weaken lint rules** in `analysis_options.yaml` to make warnings disappear. Fix the underlying issue.
- **Do not reach across feature boundaries.** One feature should not import from another feature's internal folders. If two features need to share code, put it in `lib/core/` or extract a shared feature.

## Common tasks

### Add a model

Models live in `lib/features/<feature>/data/models/`. Each model **extends** the domain entity and adds `fromJson` / `toJson`:

```dart
class OrderModel extends Order {
  const OrderModel({required super.id, required super.total});
  factory OrderModel.fromJson(Map<String, dynamic> json) => ...;
  Map<String, dynamic> toJson() => ...;
}
```


### Add a repository

Repositories have two parts:
1. **Abstract contract** in `domain/repositories/<feature>_repository.dart` — only method signatures, returning domain entities
2. **Concrete implementation** in `data/repositories/<feature>_repository_impl.dart` — uses datasources, returns concrete `Model` instances which are also entities

The presentation layer depends only on the abstract contract.


### Add a screen

Screens go in `lib/features/<feature>/presentation/pages/`. They consume state management from `lib/features/<feature>/presentation/providers/` and should contain layout logic only — no HTTP, no DB calls. If you need data, go through the state management.


## Project structure (top level)
agent_test/
├── assets/                  # images, icons, fonts, animations, translations
├── lib/
│   ├── core/                # shared infrastructure
│   │   ├── network/             # dio client and interceptors
│   │   ├── storage/             # storage service wrappers
│   │   ├── theme/               # AppTheme, AppColors
│   │   ├── constants/           # AppAssets and other constants
│   │   └── errors/              # exceptions and failures
│   ├── features/            # feature modules
│   │   └── sample/              # delete this once you have real features
│   └── main.dart
├── test/                    # tests mirroring lib/
├── analysis_options.yaml
└── pubspec.yaml
