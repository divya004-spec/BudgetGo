# BudgetGo — Travel More. Spend Smarter.

**BudgetGo** is a budget-first travel app for Android, built with Flutter.
Instead of "where do you want to go?", it asks **"how much do you have?"**

> *"I have ₹10,000 for 4 people. Where can we go, and what do we get?"*

Enter a budget, group size, starting city and maximum distance. BudgetGo ranks real trips from real operators by how well they fit, shows exactly what each costs, and lets you book a request in the app or contact the operator directly. It then tracks what you actually spend against the plan.

## Screenshots

| Home | Search | Explore |
|:---:|:---:|:---:|
| <img src="docs/screenshots/02_home.png" width="220"> | <img src="docs/screenshots/03_home_search.png" width="220"> | <img src="docs/screenshots/04_explore.png" width="220"> |

| Trip details | Bookings | Expenses |
|:---:|:---:|:---:|
| <img src="docs/screenshots/05_trip_details.png" width="220"> | <img src="docs/screenshots/06_bookings.png" width="220"> | <img src="docs/screenshots/07_expenses.png" width="220"> |

| Operator | Profile | Splash |
|:---:|:---:|:---:|
| <img src="docs/screenshots/09_operator.png" width="220"> | <img src="docs/screenshots/08_profile.png" width="220"> | <img src="docs/screenshots/01_splash.png" width="220"> |

> These are design previews rendered from the app's layout using the real output of its search engine (₹10,000, 4 travellers, Mumbai, up to 300 km). To use screenshots from your own phone instead, see [Replacing the screenshots](#replacing-the-screenshots).

## Features

| Area | What works |
|---|---|
| **Home** | Total / per-person budget toggle, quick budget chips, live "₹ per person" calculator, starting city picker, destination picker, traveller stepper, distance slider, date picker, validation |
| **Explore** | Ranked results with budget-match badges (within / slightly over / over), filter by category and operator, sort (best match, price, distance), "show over budget" switch, cheapest-alternative suggestion when nothing fits |
| **Trip details** | Cost breakdown (transport, stay, food, activities) per person and per group, budget remaining, inclusions / exclusions, operator info, price-comparison links, save to favourites |
| **Book in app** | Traveller details form that saves a booking *request*, with honest wording that the operator must confirm |
| **Contact operator** | Opens the official website, copies a ready-made enquiry message, then lets you save the booking you arranged |
| **Bookings** | Upcoming / Past / Cancelled, status (requested, confirmed, completed, cancelled), price status (estimated, listed, quoted, confirmed), paid toggle, add external bookings |
| **Expenses** | Planned vs actual per category, remaining budget, budget alerts, per-person share, who paid what, add and delete expenses |
| **Profile** | Name, phone, home city, default group size and budget type, travel styles, saved travellers, saved trips, sample data, clear data |
| **Storage** | Everything is saved on the phone (SharedPreferences) and survives restarts |

## Real operators

BudgetGo suggests trips from real companies. Names and websites are real; there is no invented contact data. Enquiries go through each operator's official site.

| Operator | Type | Trips in app | Where the data comes from |
|---|---|---|---|
| [Veena World](https://www.veenaworld.com) | National tour operator | 4 | Package names from its Maharashtra packages page; prices are **estimates** |
| [Kesari Tours](https://www.kesari.in) | National tour operator | 2 | Group tours across India; prices are **estimates** (no public Maharashtra price list found) |
| [Treks and Trails India](https://www.treksandtrails.org) | Small / local operator | 7 | Trip names and **listed prices** from its Mumbai weekend page (Dec 2026) |
| [Flamingo Travels](https://www.flamingotravels.co.in) | Small / local operator | 4 | Budget ranges from its blog for 2-night weekend getaways; **estimates** |
| [MTDC Resorts](https://www.mtdc.co) | Government (Maharashtra) | 4 | Resort locations from the MTDC resorts brochure; tariffs are **estimates** |

Comparison links to [Thrillophilia](https://www.thrillophilia.com) and [TravelTriangle](https://traveltriangle.com) are shown on each trip.

### Prices are never presented as guaranteed

Every trip is labelled either **Estimated price** or **Operator-listed price**, and the trip screen says clearly that it is not a confirmed booking price. A booking only becomes **Confirmed price** when *you* enter the amount the operator confirmed.

Operator prices change, so please confirm with the operator before paying. To add your own local operators or update prices, edit [`lib/data/providers_data.dart`](lib/data/providers_data.dart) and [`lib/data/trips_data.dart`](lib/data/trips_data.dart).

## How the budget engine works

All of this lives in [`lib/services/trip_search_service.dart`](lib/services/trip_search_service.dart) and is covered by unit tests.

1. **Budget** — a per-person budget is multiplied by travellers; a total budget is divided by them. (₹5,000 for 3 people is ₹1,666.67 each.)
2. **Distance** — approximate road distance = straight-line distance × 1.25 from the starting city. A chosen destination ignores the distance limit.
3. **Cost for your city** — each trip has a reference departure city (Mumbai). From another city the transport part is rescaled by distance.
4. **Fit** — total ≤ budget is *within*; up to 10% above is *slightly over*; anything more is *over* (hidden unless you switch it on).
5. **Ranking score** — 100 points for within budget (60 for slightly over), up to 20 for using most of the budget, up to 20 for being closer.

## Tech stack

- Flutter + Dart, Material 3, Android first
- [`provider`](https://pub.dev/packages/provider) for state management
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) for on-device storage
- [`url_launcher`](https://pub.dev/packages/url_launcher) to open operator websites
- Business logic (search, budget, models) is plain Dart with no Flutter imports, so it is easy to test

## Project structure

```
lib/
├── main.dart
├── app/                  app widget and theme
├── core/
│   ├── constants/        colours, strings
│   ├── utils/            rupee/date formatting, distance maths, UI helpers
│   └── widgets/          trip card, badges, pickers, buttons, empty state
├── models/               Trip, Place, TravelProvider, Booking, ExpenseEntry, UserProfile, SearchQuery
├── data/                 real operators, trips and places
├── services/             trip search + budget engine, contact/website helpers
├── state/                AppState (ChangeNotifier + local persistence)
├── navigation/           bottom navigation
└── features/
    ├── splash/  home/  explore/  trips/  providers/
    └── bookings/  expenses/  profile/
test/                     unit tests (search engine, budget maths) and widget tests
```

## Run it

1. Install [Flutter](https://docs.flutter.dev/get-started/install) and run `flutter doctor`.
2. Clone and open the project:
   ```
   git clone https://github.com/divya004-spec/BudgetGo.git
   cd BudgetGo
   flutter pub get
   ```
3. Connect an Android phone (USB debugging on) or start an emulator, then:
   ```
   flutter devices
   flutter run
   ```
4. Try it: on **Profile**, tap **Load sample data** to fill Bookings and Expenses instantly.

### Tests and checks

```
flutter analyze
flutter test
```

### Build an APK

```
flutter build apk --release
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`.

## Replacing the screenshots

1. Run the app on your phone and open each screen.
2. Take a screenshot on the phone and copy the images to `docs/screenshots/`.
3. Keep the same file names (`02_home.png`, `04_explore.png`, ...) and the README updates itself.

## Roadmap

- [x] Phase 1: theme, splash, navigation, home
- [x] Phase 2: working search, budget calculator and sample data
- [x] Phase 3–5: discovery, comparison, trip details, in-app booking request, contact operator
- [x] Phase 7 (local): My bookings and expense tracking, stored on the device
- [ ] External booking photo upload with OCR autofill (Google ML Kit)
- [ ] Firebase Authentication and Cloud Firestore sync
- [ ] Google Maps / Routes API for exact distances
- [ ] Provider dashboard so operators can publish their own packages
- [ ] Real payments and live availability (needs operator integration)

## Honest limits

- There is no payment or live availability yet. "Book in app" saves a **request** on your phone; the operator must confirm.
- Distances are approximate. Prices are estimates or operator-listed figures and can change.
- Data is stored only on the device for now.

---

Built by Divya Digambar Basutkar as a Flutter portfolio project.
