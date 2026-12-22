# NutriTrack

Meals, daily goals and XP. Built with Flutter, Firebase Authentication and Cloud Firestore.

## Run it

1. Install the **Flutter** and **Dart** extensions in Visual Studio Code.
2. Open this folder and run `flutter pub get`.
3. In the Firebase console (project `nutritrack-2a3c4`), turn on **Email/Password** sign-in and publish `firestore.rules`.
4. Pick an Android device or Chrome, then press **F5**.

Start with a new account. Meals from older versions were saved in other formats.

Run the tests with `flutter test`.

## Team

| Member | Parts |
|---|---|
| Aldan Joseph Carlo C. Mahinay | XP tab, XP rules, level strip and popup, meal plan |
| Heizel Ann V. Manlangit | Fuel tab, meal form, Firebase login, profile |
| Rein Avenido | Today tab, custom goals, Firestore database, MealStore |

## Database

```
users/<uid>               name, email, dailyBudget, calorieGoal, proteinGoal, carbsGoal, fatGoal
users/<uid>/meals/<id>    name, type, eatenAt, cost, calories, protein, carbs, fat, sample
users/<uid>/goals/<id>    name, track, atMost, target, from, until, log, sample
```

`firestore.rules` lets each user read and write only their own `users/<uid>` data.

## XP rules (lib/data/game.dart)

- +10 XP for every meal
- +20 XP for the 3rd meal of a day
- +15 XP for each of your own goals, each day you finish it
- "At most" goals pay when the day is over
- 100 XP = 1 level

XP is never saved. It is counted from your meals and goals every time.
