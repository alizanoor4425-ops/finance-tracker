# Finance Tracker

A Flutter finance tracker for keeping tabs on daily income and expenses.

## Features

- Dashboard with balance, total income, and total expenses.
- Weekly spending bars and a category-wise expense donut chart.
- Add, edit, and delete transactions with a title, amount, category, date, and type.
- Category filters on the full transaction list.
- Reactive app state managed with GetX.

Sample transactions are provided on first launch. Transaction data is held in
memory and resets when the app is restarted.

## Run

```shell
flutter pub get
flutter run
```

Run the widget tests with `flutter test`.
