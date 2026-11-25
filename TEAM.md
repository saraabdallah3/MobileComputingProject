# Team split (5 parts)

| Part | Member | Topic |
|---|---|---|
| 1 | ______ | Project setup, Firebase, authentication |
| 2 | ______ | Catalog and search (text, voice, barcode) |
| 3 | ______ | Rental cart, pricing, player rentals |
| 4 | ______ | Owner inventory (categories, equipment) |
| 5 | ______ | Returns, report, security rules, tests, docs |

## Files per part

### Part 1: setup and authentication

```
.gitignore  pubspec.yaml  analysis_options.yaml  firebase.json  tool/setup.dart
lib/main.dart  lib/app.dart  lib/firebase_options.dart
lib/models/app_user.dart
lib/services/auth_service.dart
lib/screens/auth/
lib/utils/app_exception.dart  lib/utils/formatters.dart  lib/utils/validators.dart
lib/widgets/common.dart
```

Plus the files the setup creates: `android/`, `.metadata`, `pubspec.lock`.

Explain: Firebase start-up, sign-up, birthdate picker, remember me, password
reset, how the role decides which home screen opens.

### Part 2: catalog and search

```
lib/models/category.dart  lib/models/equipment.dart
lib/services/catalog_service.dart
lib/utils/search.dart
lib/widgets/equipment_card.dart  lib/widgets/voice_search_button.dart
lib/screens/shared/barcode_scanner_screen.dart
lib/screens/player/shop_screen.dart  lib/screens/player/equipment_details_screen.dart
```

Explain: live Firestore streams, category filter, the three kinds of search.

### Part 3: cart and rentals

```
lib/models/cart_item.dart  lib/models/rental.dart
lib/services/cart_service.dart  lib/services/rental_service.dart
lib/utils/pricing.dart
lib/widgets/rental_tile.dart
lib/screens/player/player_home.dart  lib/screens/player/cart_screen.dart
lib/screens/player/my_rentals_screen.dart
```

Explain: `ChangeNotifier` cart, cost formula, the Firestore transaction.

### Part 4: owner inventory

```
lib/services/inventory_service.dart
lib/screens/owner/owner_home.dart  lib/screens/owner/categories_screen.dart
lib/screens/owner/equipment_list_screen.dart  lib/screens/owner/equipment_form_screen.dart
```

Explain: add / edit / delete, form validation, keeping stock correct on edit.

### Part 5: returns, report, security

```
lib/services/report_service.dart
lib/screens/owner/returns_screen.dart  lib/screens/owner/report_screen.dart
firestore.rules
test/widget_test.dart
README.md  TEAM.md
```

Explain: return transaction, date range queries, each security rule, tests.

## GitHub workflow

Each member commits **their own files from their own GitHub account**, so the
history shows who did what. Set your identity once:

```bash
git config --global user.name "Your Name"
git config --global user.email "the email of your GitHub account"
```

### Part 1 goes first

Run the setup in the full project folder (see README). Create an **empty**
repository on GitHub, add the four teammates under Settings > Collaborators,
then in a **new** folder containing only your files:

```bash
git init -b main
git add .
git commit -m "Project setup and authentication"
git remote add origin https://github.com/USERNAME/padel-rental.git
git push -u origin main
```

### Parts 2 to 5

```bash
git clone https://github.com/USERNAME/padel-rental.git
cd padel-rental
git switch -c part2-catalog          # use your own part name
# copy your files into the same paths, then:
git add .
git status                           # check only your files are listed
git commit -m "Add catalog and search"
git push -u origin part2-catalog
```

On GitHub open a Pull Request, ask a teammate to review it, and merge with
**Create a merge commit**. Commit in a few small steps (model, service, screen)
rather than one big upload.

Merge in order 1, 2, 3, 4, 5. The parts depend on each other, so the app
builds only after all five are merged. Then everyone runs:

```bash
git switch main
git pull
flutter pub get
flutter run
```

Fixes found while testing go in new branches and pull requests too.
