# Tagamlar 🍽️

Multi-app food delivery platform: customers order from local restaurants, restaurants manage incoming orders, couriers deliver.

## Apps

| App | Folder | Description |
|-----|--------|-------------|
| 🔴 **Customer** | [`customer/`](customer/) | Browse restaurants by city, order food, track delivery |
| 🟢 **Restaurant** | [`restaurant/`](restaurant/) | Kitchen board: accept orders, manage menu & prices |
| 🛵 Courier | *(planned)* | Delivery driver app |

## Features (current)

- 4 languages: Türkmençe, Русский, English, Türkçe
- 7 supported cities (Aşgabat, Balkanabat, Türkmenbaşy, Mary, Baýramaly, Türkmenabat, Daşoguz) — customers see only their city's restaurants
- Sign up / sign in with phone number (+993)
- Multi-cart (one saved cart per restaurant), favorites, re-order
- Cash on delivery, prices in TMT
- Live order status tracking; restaurant kitchen workflow (accept → prepare → ready → courier)

## Tech

- **Flutter** (Dart) — one codebase for Android & iOS
- State: `provider` · Persistence: `shared_preferences`
- Backend: currently demo data; **Firebase** (phone auth + Firestore) planned next

## Run

```bash
cd customer   # or restaurant
flutter pub get
flutter run
```
