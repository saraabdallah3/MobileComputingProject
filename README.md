# Padel Equipment Rental & Management System

Flutter (Android) app with Firebase Authentication and Cloud Firestore.

## What you need

- Flutter **3.44 or newer** (`flutter --version`, update with `flutter upgrade`)
- Android Studio with an Android SDK
- Node.js, then the Firebase CLI: `npm install -g firebase-tools`
- A Google account
- A real Android phone (Android 7.0+) is best for camera and voice search

## First-time setup (one person, once)

```bash
flutter pub get
dart tool/setup.dart
```

The script:

1. creates the `android/` folder,
2. adds the internet, camera and microphone permissions,
3. downloads the packages,
4. signs you in to Firebase, creates (or reuses) a project, writes
   `lib/firebase_options.dart`, creates the Firestore database, uploads
   `firestore.rules` and enables Email/Password sign-in.

Then run `flutter run`.

Commit the generated `android/` folder, `lib/firebase_options.dart` and
`firebase.json`, so teammates only need `flutter pub get` and `flutter run`.

### If the Firebase step fails

Do it by hand in <https://console.firebase.google.com>:

1. Create a project.
2. Authentication > Sign-in method > enable **Email/Password**.
3. Firestore Database > Create database (production mode).
4. In the terminal:

```bash
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure --platforms=android
```

5. Firestore Database > Rules > paste the content of `firestore.rules` > Publish.

If creating a project from the terminal fails for a new Google account, create
it in the console first, then run the script and answer `n`.

## Owner account

1. Sign up in the app like a normal player.
2. In the Firebase console open Firestore Database > `users` > your document.
3. Change `role` from `player` to `owner`.

The app switches to the owner screens immediately. This is deliberately not
possible from inside the app, otherwise anyone could make themselves an owner.

## Demo order

1. Owner: Categories > **Add starter categories**.
2. Owner: Equipment > add items with price, quantity and barcode.
3. Player (second account): browse, search by text / voice / barcode, add to
   cart, change quantity and days, submit.
4. Owner: Returns > **Mark returned**.
5. Owner: Report > pick a date.

## Requirements checklist

| Requirement | Where |
|---|---|
| Sign-up and login | `screens/auth/` |
| Birthdate from a calendar | `signup_screen.dart` |
| Remember me, forgot password | `login_screen.dart`, `forgot_password_screen.dart`, `auth_service.dart` |
| Categories and products | `shop_screen.dart`, `equipment_details_screen.dart` |
| Text, voice, barcode search | `shop_screen.dart`, `voice_search_button.dart`, `barcode_scanner_screen.dart` |
| Rental cart, edit quantity | `cart_screen.dart`, `cart_service.dart` |
| Total cost before submission | `cart_screen.dart`, `pricing.dart` |
| View active and past rentals (My rentals) | `my_rentals_screen.dart`, `rental_service.dart` |
| Add / edit / delete equipment | `equipment_list_screen.dart`, `equipment_form_screen.dart` |
| Create categories | `categories_screen.dart` |
| Set rental price and total quantity (available quantity is maintained from stock and active rentals) | `equipment_form_screen.dart`, `inventory_service.dart` |
| Report of rentals / returns by date | `report_screen.dart`, `report_service.dart` |
| Firebase database | `services/`, `firestore.rules` |

## Database

| Collection | Fields |
|---|---|
| `users/{uid}` | name, email, phone, birthDate, role, createdAt |
| `categories/{id}` | name |
| `equipment/{equipmentId}` | name, description, categoryId, barcode, imageUrl, pricePerDay, totalQuantity, availableQuantity, lastRentalId (added when rented) |
| `rentals/{rentalId}` | userId, userName, userPhone, items (map keyed by equipment ID; each value has name, quantity, pricePerDay), days, total, status (`rented` or `returned`), rentedAt, returnedAt |

## How it behaves

- Cost = price per day x quantity x days.
- Submitting a rental and lowering the stock happen in one transaction, so it
  needs an internet connection.
- Without "Remember me", the user is signed out the next time the app starts
  from closed.
- A rental is returned as a whole, by the owner.
- Product pictures are optional web links (no Firebase Storage needed).

## Security notes and limits

- Passwords are handled by Firebase Auth and never stored by the app.
- Rules stop players from becoming owners, reading other players' rentals, or
  lowering stock without a matching rental of their own.
- Equipment writes must keep price positive and quantity fields non-negative,
  with available quantity no greater than total quantity. Owners can delete
  equipment only when no units are rented. Rental updates are owner-only and
  limited to changing an active rental to returned with a server timestamp.
- Rental creation checks the renter, required top-level fields, status, dates,
  day limit, item-count limit and positive total. Firestore rules do not
  iterate through the rental's item map or recalculate line subtotals. A
  modified client could therefore submit a rental line without a matching
  stock update or a total that does not equal the line calculations. A
  production system should validate and create rentals in a Cloud Function.
- Dates in reports follow the time zone of the owner's phone.

## Tests

`flutter test` runs pure logic and isolated widget tests without connecting to
Firebase. Firestore transaction behavior and security-rule authorization must
be tested separately with the Firebase Emulator.

```bash
flutter analyze
flutter test
```
