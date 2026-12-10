# NutriTrack

A food log, meal planner and pantry for college students on a budget. Built with Flutter and Dart.

## Run it in Visual Studio Code

1. Install the **Flutter** and **Dart** extensions.
2. Open this folder in VS Code.
3. Run `flutter pub get` in the terminal.
4. Pick a device, then press **F5**.

The app is connected to the Firebase project **nutritrack-app-adf85** (Email/Password and Anonymous sign-in, Cloud Firestore in Singapore). Register an account, or pick **Continue as guest** to start right away, empty or with a sample week.

A guest's data is saved like any account's. To keep it after logging out, open XP → Profile → **Create account**: the guest becomes a normal account with the same data. Logging out as a guest without creating an account loses that data, and the app warns first.

The Firebase settings are in `lib/firebase_options.dart` (Android, Web and Windows). If the security rules change, publish them again with `firebase deploy --only firestore:rules`.

## What is in the app

| Tab | Features |
|---|---|
| Today | Streak, meals and budget for today, Fuel and XP previews, next meal, items to buy, today's goals, your own goals (add, edit, remove with Undo), Edit daily targets |
| Fuel | Food log by day, Protein, Carbs and Fat totals, planned meals not eaten yet, delete with Undo |
| Plan | Weekly meal plan by day, check a meal to log it, budget per day, budget bar, unplanned meals |
| Pantry | Quantity, unit, category and expiry, Use soon and Running low, search and category filters, Clear filters, shopping list, move bought items to the pantry |
| XP | Level, XP bar, badges with progress meters, next badge, profile, turning a guest into an account, log out |

XP: 10 per meal, 15 per day under budget, 5 per item moved from the shopping list to the pantry.

## Project layout

- `lib/data/meal_store.dart`: app state, XP, badges, Undo
- `lib/models/`: Meal, PantryItem, ShoppingItem, PlannedMeal, CustomGoal, UserProfile
- `lib/screens/`: one file per screen
- `lib/services/`: Firebase sign-in, user profiles, Firestore sync
- `firestore.rules`: each user can only read and write their own data
- `test/`: unit and widget tests (`flutter test`)

## Security rules tests

`firestore-tests/` checks that each user can only reach their own data: the owner can create, read, update and delete, while another user or a signed-out visitor is denied, and bad data is rejected. It needs Node.js and Java:

```
cd firestore-tests
npm install
npm test
```
