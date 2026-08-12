# Submission

## Project

**Nearby Store**

A Flutter application that allows customers to discover products from nearby stores using their current GPS location and place orders. A separate Store module provides product and stock management.

## Architecture

The application follows a clean layered architecture:

```text
UI / Screens
      ↓
Provider / ChangeNotifier
      ↓
Controller
      ↓
Service
      ↓
API
      ↓
HTTP Client
      ↓
Express Backend
```

### UI Layer

Flutter screens and reusable widgets are responsible for presentation and user interaction.

### Controller Layer

Provider with `ChangeNotifier` is used for state management.

Controllers manage application state and expose actions to the UI.

Main controllers include:

- LocationController
- StoreController
- ProductController
- CartController
- OrderController
- ConnectivityController

### Service Layer

Services contain business/application logic and coordinate API calls and caching.

### API Layer

API classes handle communication with the backend REST APIs.

## State Management

Provider / ChangeNotifier is used as required by the assignment.

The application handles the following states:

- Loading
- Success
- Empty
- Error
- Offline

Location-specific states are also handled for disabled services, denied permissions, and permanently denied permissions.

## Caching Strategy

Flutter-side caching is implemented using local storage.

### Store Cache

After a successful nearby-store request, the returned stores are cached locally.

When the backend cannot be reached, the application attempts to display the cached store list.

### Product Cache

Products are cached using a store-specific cache key. This keeps cached products separated by store.

### Why this approach?

The assignment has a limited implementation window, so a lightweight local cache was selected instead of introducing a larger local database layer.

## No Internet Handling

Connectivity is monitored using `connectivity_plus`.

When the user is offline:

- Previously cached stores can still be displayed.
- Previously cached products can still be displayed.
- An offline banner informs the user.
- Order placement is disabled.

Order creation is not queued offline because the backend must validate stock and create the order.

## Store Prioritisation

Store distance is calculated from the customer's current GPS location.

The prioritisation logic considers both:

1. Distance from the customer.
2. Product availability/stock.

The intended behavior is:

```text
Nearest store
     ↓
Product available?
   ↙       ↘
 Yes       No
  ↓         ↓
Prioritize  Check next nearest
              ↓
        Product available?
              ↓
        Prioritize available store
```

This prevents a store with no available stock from being preferred simply because it is geographically closer.

## Trade-offs

### Local caching

A lightweight local cache was chosen to satisfy the caching requirement while keeping the implementation simple and maintainable within the assignment time limit.

A production application could use a more structured local database if the cached dataset became large.

### Offline orders

Orders are not stored in an offline queue. This is intentional because an order depends on current backend stock validation.

A production implementation could add an offline queue with server-side conflict resolution.

### Backend

The backend is a simple Express REST API suitable for demonstrating the required application flows.

A production system would typically use a persistent database, authentication, authorization, stronger validation, and transactional inventory updates.

## Completed Features

### Customer

- [x] Current GPS location
- [x] Location permission handling
- [x] Nearby stores
- [x] Distance-based store ordering
- [x] Product listing
- [x] Product search
- [x] Product details
- [x] Add to cart
- [x] Increase/decrease quantity
- [x] Remove products from cart
- [x] Order summary
- [x] Checkout form
- [x] Customer name
- [x] Customer phone
- [x] Delivery address
- [x] Place order
- [x] Order success screen
- [x] Backend stock deduction

### Store

- [x] Store selection from API
- [x] Store Dashboard
- [x] Product management
- [x] Add product
- [x] Edit product
- [x] Delete product
- [x] Stock management

### Technical Requirements

- [x] Provider / ChangeNotifier
- [x] HTTP API integration
- [x] cached_network_image
- [x] Controller → Service → API architecture
- [x] Loading states
- [x] Empty states
- [x] Error states
- [x] Location error states
- [x] No internet handling
- [x] Flutter-side caching
- [x] Production backend deployment

## Pending / Future Features

The following are not required for the core assignment flow but would be useful in a production version:

- User authentication and authorization.
- Persistent production database.
- Order history.
- Payment integration.
- Push notifications.
- Advanced inventory management.
- Automated tests.
- Offline order queue with conflict resolution.
- Analytics and monitoring.

**Important:** Store creation and the complete nearest-out-of-stock → next-nearest-available recommendation flow should only be marked complete if demonstrated in the submitted build. If not demonstrated, these should be treated as pending rather than claimed as completed.

## Backend Deployment

The backend is deployed on Render.

Production API:

https://nearby-store-backend.onrender.com

Health endpoint:

https://nearby-store-backend.onrender.com/api/health

Backend repository:

https://github.com/satyam184/nearby_store_backend

Flutter repository:

https://github.com/satyam184/nearby_store_app

Uptime monitoring is configured for the health endpoint.

## AI Usage

AI assistance was used during development for:

- Architecture planning.
- Documentation preparation.

Generated suggestions were reviewed, adapted to the project, and tested during development.

## Time Taken

Approximately 6 hours, including:

- Backend development.
- Flutter application development.
- API integration.
- GPS/location implementation.
- Store and product flows.
- Cart and order flow.
- Caching and offline handling.
- Backend deployment.
- Testing and documentation.

## Submission Contents

- Flutter GitHub repository.
- Release APK.
- README.md.
- SUBMISSION.md.
