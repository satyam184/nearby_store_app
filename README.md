# Nearby Store

A Flutter application for discovering products from nearby stores using the customer's current GPS location, browsing products, managing a cart, and placing orders. The application also provides a Store module for product and stock management.

## Features

### Customer
- Fetch the customer's current GPS location.
- Show nearby stores based on the current location.
- Prioritize/sort stores based on distance.
- Browse products from a selected store.
- Search products.
- View product details.
- Add products to the cart.
- Increase/decrease product quantity.
- Remove products from the cart.
- View an order summary.
- Enter customer name, phone number, and delivery address.
- Place an order.
- Show an order-success screen.

### Store
- Select a store from the backend.
- Open the Store Dashboard.
- View/manage store products.
- Add products.
- Edit products.
- Delete products.
- Manage product stock.

### Offline & Caching
- Cache nearby stores locally.
- Cache product data locally.
- Display previously cached data when the API is unavailable.
- Show an offline indicator.
- Disable order placement while offline because order creation and stock validation require the backend.

## Architecture

The Flutter application follows a layered architecture:

```text
UI / Screens
      ↓
Provider / ChangeNotifier Controllers
      ↓
Services
      ↓
API Classes
      ↓
HTTP Client
      ↓
Express Backend
```

### Controllers

Controllers use `ChangeNotifier` and Provider to manage UI state and user interactions.

Examples include:

- `LocationController`
- `StoreController`
- `ProductController`
- `CartController`
- `OrderController`
- `ConnectivityController`

### Services

Services contain application/business logic and coordinate API calls and local caching.

### API Layer

API classes are responsible for communication with the REST backend.

## Tech Stack

### Flutter
- Flutter
- Dart
- Provider
- `http`
- `cached_network_image`
- `geolocator`
- `shared_preferences`
- `connectivity_plus`

### Backend
- Node.js
- Express.js
- REST APIs
- Render

## Backend

Production API:

https://nearby-store-backend.onrender.com

Health endpoint:

https://nearby-store-backend.onrender.com/api/health

The backend repository is separate from the Flutter application.

## Running the Flutter App

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

For Android:

```bash
flutter run
```

For iOS:

```bash
flutter run
```

## Running the Backend Locally

Clone the backend repository and install dependencies:

```bash
npm install
```

Start the development server:

```bash
npm run dev
```

The local backend is expected to run on:

```text
http://localhost:3000
```

## Production API Configuration

The Flutter application uses the deployed Render backend for production.

Update the API base URL in:

```text
lib/core/constants/api_constants.dart
```

Production base URL:

```text
https://nearby-store-backend.onrender.com
```

Do not add `/api` twice if individual API constants already contain the `/api` path.

## Caching Strategy

The application uses Flutter-side local caching to reduce unnecessary API calls and provide useful behavior when the backend is temporarily unavailable.

### Nearby Stores

After a successful nearby-store API response, the store list is saved locally.

If the API cannot be reached, the application attempts to load the previously cached stores.

### Products

Products are cached separately for each store. This prevents products belonging to one store from being mixed with another store's cached data.

### Offline Behavior

When there is no internet connection:

1. Cached stores/products can still be displayed if they were previously loaded.
2. An offline banner is displayed.
3. Operations requiring the backend, especially order creation, are disabled.

Orders are not queued locally because stock validation and order creation must be performed by the backend.

## Store Prioritisation

Nearby stores are ordered using the customer's current GPS location.

For a requested product, a store that cannot fulfil the product because its stock is unavailable should not be preferred over a farther store where the product is available.

The intended prioritisation is:

```text
Customer location
       ↓
Calculate/store distance
       ↓
Check product availability
       ↓
Nearest store with available stock
       ↓
Prioritize/suggest that store
```

This avoids recommending a nearby store that cannot fulfil the requested product.

## Error & Empty States

The application handles:

- Loading state
- Empty state
- API/server error
- Location service disabled
- Location permission denied
- Location permission permanently denied
- No internet connection
- Cached-data fallback

## Building the APK

Run:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

The generated APK is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Project Structure

```text
lib/
├── core/
│   ├── cache/
│   ├── constants/
│   └── network/
├── controllers/
├── data/
│   ├── api/
│   ├── models/
│   └── services/
├── screens/
│   ├── customer/
│   └── store/
└── widgets/
```

## Future Improvements

Possible production improvements include:

- User authentication.
- Persistent production database.
- Order history.
- Payment integration.
- Push notifications.
- Advanced inventory management.
- Automated unit/widget/integration tests.
- Offline order queue with server-side conflict resolution.
- More comprehensive store and product analytics.

## Repository

Flutter application:

https://github.com/satyam184/nearby_store_app

Backend:

https://github.com/satyam184/nearby_store_backend
