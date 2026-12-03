# Farm House mobile app — handover

Flutter grocery marketplace app for customers and farms. Customers browse products, order and track purchases; farm users manage products, inventory and orders. The project lives in [`grocery_store_app/`](./grocery_store_app/). The platform owner's super-admin dashboard and Express API are separate repositories.

## Current state

The app is not yet live. The recent checkout changes place an order before payment: after the farm accepts, the customer can open Paystack from the order details. The new API/app payment integration requires end-to-end testing with a test database, real device and Paystack sandbox before production. Farm payout accounts, webhook delivery, retries, refunds and settlement reconciliation also need verification. Do not take real payments until those checks pass.

## Run locally

Requirements: Flutter with Dart SDK compatible with `^3.9.2`, an Android or iOS toolchain, and access to the Git dependency `gaiusprime007/api_services` referenced by `pubspec.yaml`.

```sh
cd grocery_store_app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://YOUR_API_HOST:4000
```

Start the API separately only when appropriate and use the actual configured port. Android emulators generally reach the host via `10.0.2.2`; a physical device needs a reachable host address. The current default in `lib/constants/api_constants.dart` is a machine-specific local network address, so provide `API_BASE_URL` explicitly. Use HTTPS and suitable server configuration for remote environments.

For checks:

```sh
flutter analyze
flutter test
```

The Flutter SDK was not available in the previous development environment, so these checks and platform builds must be run by the recipient. Native device permissions, signing, developer accounts and release configuration need to be checked before distribution.

## Project layout

- `grocery_store_app/lib/features/`: customer, farm, checkout, order and other screens, state and repositories.
- `grocery_store_app/lib/constants/api_constants.dart`: API routes and base URL.
- `grocery_store_app/lib/features/checkout/`: checkout and payment UI.
- `grocery_store_app/lib/features/orders/`: order history and payment action.
- `grocery_store_app/test/`: Flutter tests.

The nested [`grocery_store_app/README.md`](./grocery_store_app/README.md) contains an older audit and may describe previous API and payment behaviour; this handover and the current code take precedence.

## Handover notes

Get access to the API repository and the private Git dependency if needed. Obtain environment settings and any signing materials through a secure channel; do not commit credentials. Coordinate the API version, mobile build, farm payout setup and super-admin configuration before testing the complete workflow.
