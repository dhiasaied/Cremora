<div align="center">

# Cremora

**Crafted scoop by scoop.**

A premium Flutter application where guests design their own ice cream: base, flavours and toppings. Each layer is rendered live as a hand-drawn vector illustration.

![Flutter](https://img.shields.io/badge/Flutter-3.27-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.6-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-5B2A86)
![Version](https://img.shields.io/badge/version-1.0.0-2F45FF)

</div>

---

## Table of Contents

- [Overview](#overview)
- [Project Objectives](#project-objectives)
- [Features](#features)
- [Technologies Used](#technologies-used)
- [UI/UX Design](#uiux-design)
- [Project Architecture](#project-architecture)
- [Installation](#installation)
- [Getting Started](#getting-started)
- [Project Structure](#project-structure)
- [Configuration](#configuration)
- [Screenshots & Preview](#screenshots--preview)
- [Video Presentation](#video-presentation)
- [Performance & Optimization](#performance--optimization)
- [Responsive Design](#responsive-design)
- [Security](#security)
- [Future Improvements](#future-improvements)
- [Author](#author)
- [License](#license)

---

## Overview

**Cremora** is a modern ice-cream ordering experience built entirely with **Flutter** and **Dart**. A single codebase runs on **Android**, **iOS** and the **Web**.

At its heart is an interactive **builder**. Guests spin a curved selection wheel to choose a base, stack up to three scoops, finish with toppings, then name and order their creation. Every cone, cup, scoop, sauce and sprinkle is drawn programmatically with `CustomPainter`, so the app ships **without a single image asset** for its food artwork.

Around the builder, Cremora offers:

- signature creations
- a cart and checkout flow
- simulated live order tracking
- favourites and order history
- a **Theme Studio**, where users repaint the entire application in any colour they like

> **Note.** Cremora is a front-end application. Menu data lives in a local catalogue, and the kitchen progress after checkout is simulated on the device. No backend or payment service is connected.

---

## Project Objectives

| Objective | How Cremora addresses it |
|---|---|
| **Delightful product customisation** | A step-by-step builder with a tactile arc wheel, animated scoop drops and instant price feedback |
| **Premium, distinctive brand identity** | Editorial serif typography, a warm cream palette and a custom wordmark |
| **User-controlled theming** | A colour selector with curated palettes, a custom HSV mixer and dark mode, applied app-wide in real time |
| **One codebase, many platforms** | A single Flutter project targeting Android, iOS and Web |
| **Clean, maintainable code** | Feature-first folders, a single source of menu data and `ChangeNotifier` controllers with unit tests |

---

## Features

### Ice-Cream Builder
- **Four guided steps**: *Base → Flavours → Toppings → Finish*, each reachable from a tab bar
- **Curved arc wheel**: you can drag, fling, scroll with a mouse wheel or tap. The item in focus grows and gains an accent-coloured ring
- **Live preview**: new scoops drop in with a bounce, toppings pop on and base changes spring into place. The treat gently floats while idle
- **Smart rules**: up to **3 scoops** and **4 toppings**, with friendly feedback when a limit is reached. Toppings toggle on and off
- **Layer chips**: tap any scoop or topping chip under the preview to remove it
- **Undo history** (up to 40 steps) and a one-tap **Clear**
- **Finish step**: name your creation, save it to favourites and review an itemised price breakdown
- **Animated order button**: the running total counts smoothly and shows the price of the focused item. After you add to the order, it turns into *View order*

### Home
- Time-aware greeting and an accent-coloured hero card that opens the builder
- **Signature creations** carousel. Each card opens a detail sheet with quantity, **Remix** (load it into the builder) and **Add to order**
- **Flavours of the season**: tapping a flavour starts a new build with that scoop
- Promotional banner and an inline colour-swatch row

### Cart & Orders
- Identical creations **merge automatically** into a single line
- Quantity stepper, **swipe to delete** with *Undo*, subtotal, service fee and total
- **Order tracking** screen with a pickup code, a carousel of the ordered treats and a three-stage progress stepper (*Received → Scooping → Ready*) that advances in real time
- **Order history** tab with live status badges

### Favourites & Profile
- Favourites grid with quick *add to order*. Favourites are matched by recipe, not by name
- Profile with an editable pickup name, order, favourite and points statistics, appearance settings and allergen information

### Theme Studio (Colour Selector)
- **8 curated palettes**: Royal Cobalt, Pistachio, Raspberry, Espresso, Mango Sorbet, Blue Lagoon, Ube Velvet and Black Sesame
- **Custom colour mixer**: a draggable hue ring plus *Richness* (saturation) and *Depth* (brightness) sliders
- **Light / dark mode** toggle
- Changes apply **instantly across every screen**, even inside the illustrations (the signature cup takes the chosen colour)
- The chosen accent colour and theme mode are **saved** and restored on the next launch

### Splash Experience
- An animated brand intro where scoops land on a cone before the wordmark rises into view. Tap to skip

---

## Technologies Used

| Technology | Version | Purpose |
|---|---|---|
| [Flutter](https://flutter.dev) | 3.27.3 (stable) | Cross-platform UI framework |
| [Dart](https://dart.dev) | 3.6.1 (SDK `^3.6.1`) | Programming language |
| Material 3 | — | Design system foundation (`useMaterial3: true`) |
| [`provider`](https://pub.dev/packages/provider) | 6.1.5+1 | State management with `ChangeNotifier` |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | 2.5.3 | Saves the theme preferences between launches |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | 6.3.0 | *Fraunces* (display) and *Plus Jakarta Sans* (body) typefaces |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) | 1.0.8 | iOS-style icon font |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | 5.0.0 | Static analysis rules (dev) |
| `flutter_test` | SDK | Unit testing (dev) |
| `CustomPainter` / Canvas API | SDK | Vector illustrations of every ingredient |

---

## UI/UX Design

### Visual Identity

| Token | Value | Usage |
|---|---|---|
| Cream | `#FBF6EE` | Light background |
| Cream Deep | `#F3EADB` | Containers |
| Ink | `#1C1830` | Primary text |
| Ink Soft | `#6E6880` | Secondary text |
| Night | `#14121D` | Dark background |
| Royal Cobalt *(default accent)* | `#2F45FF` | Brand accent (user-customisable) |

- **Typography**: *Fraunces* for headlines and the italic `cremora` wordmark; *Plus Jakarta Sans* for body text and UI labels.
- **Shapes**: generous corner radii (20–36 px), pill-shaped buttons and circular controls.
- **Readable text on any colour**: text on accent surfaces automatically switches between white and ink, depending on how light or dark the selected colour is.

### Interaction Design
- **Tactile feedback**: every tappable surface shrinks slightly when pressed, and important actions trigger device vibration.
- **Motion**: bounce, elastic and ease-out-back curves for scoops and toppings; cross-fades and slides between screens; animated counters and badges.
- **Forgiving flows**: undo in the builder, *Undo* after removing a cart line and clear empty states with a call to action.

---

## Project Architecture

Cremora follows a **feature-first, layered architecture** built on the `provider` package:

```
┌──────────────────────────────────────────────────────────┐
│                     Presentation                         │
│  features/*  (screens, widgets, painters, animations)    │
└───────────────▲──────────────────────────┬───────────────┘
                │ context.watch / read     │ user actions
┌───────────────┴──────────────────────────▼───────────────┐
│                  State (ChangeNotifier)                  │
│  ThemeController · BuilderController · ShopController    │
└───────────────▲──────────────────────────┬───────────────┘
                │                          │
┌───────────────┴──────────┐   ┌───────────▼──────────────┐
│   Data layer             │   │  Persistence             │
│   models · catalog       │   │  shared_preferences      │
└──────────────────────────┘   └──────────────────────────┘
```

| Controller | Responsibility |
|---|---|
| `ThemeController` | Accent colour, light/dark mode, preset naming, saving and restoring preferences |
| `BuilderController` | Current step, wheel focus per step, the creation being built, add/remove rules and undo history |
| `ShopController` | Cart lines and totals, favourites, order placement and history, pickup name |

**Key design decisions**
- **Single source of truth for the menu**: all bases, flavours, toppings and signature creations live in `data/catalog.dart`.
- **Immutable models**: `Creation` is immutable, uses `copyWith` and exposes a stable `signature`. The signature is used to merge identical cart lines and to match favourites.
- **Scalable illustrations**: `TreatArt` draws in a fixed 240 × 360 coordinate space, so a treat scales cleanly from a 26 px chip to a full-screen hero.
- **Theme built from one seed**: `AppTheme.build(accent, brightness)` derives the full Material 3 `ColorScheme`, plus button, card, slider, switch and snackbar themes, from the chosen accent.

---

## Installation

### Prerequisites

| Requirement | Notes |
|---|---|
| Flutter SDK | 3.27 or newer (stable channel) |
| Dart SDK | 3.6.1 or newer (bundled with Flutter) |
| Android Studio / Android SDK | For Android builds |
| Xcode (macOS only) | For iOS builds |
| Google Chrome | For running the web target |

Verify your setup:

```bash
flutter doctor
```

### Clone & install dependencies

```bash
git clone <your-repository-url> cremora
cd cremora
flutter pub get
```

---

## Getting Started

### Run in development

```bash
# List available devices
flutter devices

# Run on a connected Android/iOS device or emulator
flutter run

# Run in Chrome
flutter run -d chrome
```

### Quality checks

```bash
# Static analysis (flutter_lints)
flutter analyze

# Unit tests (builder rules, cart/order logic, favourites, theming)
flutter test
```

### Production builds

```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS (macOS only)
flutter build ios --release

# Web (output: build/web)
flutter build web --release
```

To preview the web build locally with any static file server, for example Python:

```bash
python -m http.server 8080 --directory build/web
```

Then open `http://localhost:8080`.

---

## Project Structure

```
cremora/
├── android/                          # Android host project
├── ios/                              # iOS host project
├── web/                              # Web host (index.html, manifest, icons)
├── lib/
│   ├── main.dart                     # Entry point, providers, MaterialApp & theming
│   ├── core/
│   │   ├── theme/
│   │   │   ├── app_theme.dart        # Material 3 ThemeData builder
│   │   │   ├── palette.dart          # Brand colours & accent presets
│   │   │   └── theme_controller.dart # Accent + dark mode, saved preferences
│   │   └── widgets/
│   │       └── common.dart           # Pressable, CircleIconButton, CremoraLogo,
│   │                                 # QuantityStepper, ResponsiveCenter, toasts…
│   ├── data/
│   │   ├── models.dart               # MenuItem, Creation, CartLine, Order
│   │   └── catalog.dart              # Bases, flavours, toppings, signatures
│   ├── state/
│   │   ├── builder_controller.dart   # Builder steps, rules & undo
│   │   └── shop_controller.dart      # Cart, favourites, orders
│   └── features/
│       ├── builder/                  # Builder screen & arc wheel
│       ├── cart/                     # Cart & checkout
│       ├── favourites/               # Saved creations
│       ├── home/                     # Home screen & creation detail sheet
│       ├── orders/                   # Order history & live tracking
│       ├── profile/                  # Profile & settings
│       ├── shell/                    # Bottom navigation shell
│       ├── splash/                   # Animated intro
│       ├── theme_studio/             # Colour selector & Theme Studio
│       └── treat/                    # Vector artwork (TreatArt) & animated TreatView
├── test/
│   └── logic_test.dart               # Unit tests for controllers & models
├── analysis_options.yaml
└── pubspec.yaml
```

---

## Configuration

Cremora needs **no environment variables, API keys or backend services**. Customisation happens directly in the source code:

| What to change | Where |
|---|---|
| Menu items, prices, descriptions, badges | `lib/data/catalog.dart` |
| Signature creations | `Catalog.signatures` in `lib/data/catalog.dart` |
| Scoop / topping limits | `Creation.maxScoops`, `Creation.maxToppings` in `lib/data/models.dart` |
| Service fee | `ShopController.serviceFee` in `lib/state/shop_controller.dart` |
| Brand neutrals & accent presets | `lib/core/theme/palette.dart` |
| Default accent colour | `CremoraPalette.defaultPreset` (the first entry in `presets`) |
| Fonts & component styling | `lib/core/theme/app_theme.dart` |
| Simulated kitchen timings | `Order.stageAt()` in `lib/data/models.dart` |

**Saved preferences:**

| Key | Value |
|---|---|
| `cremora.accent` | Accent colour stored as a 32-bit ARGB integer |
| `cremora.mode` | `light` or `dark` |

**Application identifiers:**

| Platform | Identifier |
|---|---|
| Android | `com.cremora.cremora` |
| Version | `1.0.0+1` (from `pubspec.yaml`) |

---

## Screenshots & Preview

> Screenshots have not yet been added to this repository.

To add them, capture the main screens (Home, Builder, Finish, Cart, Order Tracking and Theme Studio, in light and dark mode), place the images in a folder such as `docs/screenshots/`, and reference them here:

```markdown
| Home | Builder | Theme Studio |
|:---:|:---:|:---:|
| ![Home](docs/screenshots/home.png) | ![Builder](docs/screenshots/builder.png) | ![Theme Studio](docs/screenshots/theme-studio.png) |
```

---

## Video Presentation

> A video presentation has not yet been published for this project.

Once one is recorded, add its link or an embedded thumbnail here. A good walkthrough would cover building a triple scoop, adding it to the order, tracking the order and switching themes in the Theme Studio.

---

## Performance & Optimization

- **No image assets for food artwork**: every illustration is vector-drawn with `CustomPainter`. This keeps the bundle light and the artwork sharp at any size and screen density.
- **Targeted repaints**: `TreatPainter` and `ThumbPainter` implement precise `shouldRepaint` checks, and `TreatView` is wrapped in a `RepaintBoundary` to isolate its animations.
- **Stable textures**: random decorations (sprinkles, chips, specks) use fixed random seeds, so they look the same every frame and never flicker.
- **Lazy lists**: carousels and grids use `ListView.builder` / `SliverGrid` builders. The arc wheel only lays out items within ±4.5 positions of the focused one.
- **Lightweight state**: `context.select` limits rebuilds where only one value matters, such as the order badge in the navigation bar.
- **Icon font trimming**: release builds keep only the icons the app actually uses (Material Icons shrinks by about 99%).
- **Controlled animations**: every animation controller and timer is disposed with its widget, and static previews (cards, lists) turn animation off.

---

## Responsive Design

- **Mobile-first layouts** designed for phones in portrait orientation.
- **`ResponsiveCenter`** limits content width to 520–560 px on tablets and desktop browsers, so the phone layout stays elegant instead of stretching edge to edge.
- **Adaptive builder stage**: `LayoutBuilder` sizes the arc wheel relative to the screen (clamped between 120 and 170 px) and scales the treat preview to the remaining space.
- **Scalable artwork**: treats always fit their container while keeping their proportions.
- **Safe areas** are respected on devices with notches and gesture bars, and the floating navigation bar sits above system insets.
- **Multiple inputs**: touch gestures, mouse clicks and the **mouse scroll wheel** (on the arc wheel) all work.
- **Platform-native touches**: adaptive switches and Cupertino-style page transitions on Android and iOS.

---

## Security

Cremora is a client-side application with a deliberately small attack surface:

- **No authentication, accounts or personal data collection.** The pickup name is kept in memory only.
- **No payment processing.** Checkout creates a local, simulated order; no card or financial data is requested or stored.
- **No secrets in the codebase.** The app uses no API keys, tokens or environment credentials.
- **Minimal stored data.** `shared_preferences` stores only the accent colour and theme mode.
- **Network usage.** The only network requests come from `google_fonts`, which downloads typefaces over HTTPS from Google's font servers. To work fully offline, bundle the fonts as assets.
- **Static analysis.** `flutter_lints` rules are enforced through `analysis_options.yaml`.

> When connecting a real backend or payment provider in the future, use HTTPS, server-side price validation and the provider's official SDKs.

---

## Future Improvements

- [ ] Connect a backend API for the live menu, stock and real order processing
- [ ] Integrate a secure payment provider at checkout
- [ ] Save the cart, favourites and order history between launches (today only theme preferences are saved)
- [ ] User accounts and a real loyalty programme
- [ ] Bundle fonts locally for full offline support
- [ ] Widget and integration tests alongside the existing unit tests
- [ ] Localisation (i18n) and full accessibility audits (screen readers, contrast)
- [ ] Custom launcher icons and splash assets. Also update the web `manifest.json`, which still has the default Flutter description and colours
- [ ] Push notifications when an order is ready
- [ ] Allergen filters and nutritional information per ingredient

---

## Author

**Dhia Saied**

---

## License

No license has been specified for this project yet. All rights are reserved by the author until a license is added.

To open-source the project, add a `LICENSE` file at the repository root (for example, [MIT](https://choosealicense.com/licenses/mit/)) and update this section.

---

<div align="center">

Made with Flutter

</div>
