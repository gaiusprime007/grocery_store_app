# Farm House — Grocery Store App 🥬

A Flutter e-commerce platform that lets people order food & groceries **directly from farms**.
Two roles share **one app**:

- **Customer** — browse products, add to cart, checkout & pay (Paystack), track orders.
- **Admin** (farm / store owner) — manage products, inventory, categories and fulfil orders.

State management: **Flutter BLoC** (migrating away from GetX).
Networking: **`flutter_api_services`** (custom in-house package).
Backend (temp): `https://gauis-ecom-backend.onrender.com` — Swagger: `/api/docs`.

---

## 📋 Code Audit (2026-06-23)

Full audit performed against the **live OpenAPI spec** extracted from the Render backend.
Findings are ordered by severity. The legacy code is being **commented out, not deleted**
(per project convention) as each feature is migrated.

### 🔴 Critical

| # | Finding | Resolution |
|---|---------|------------|
| 1 | **Models use `int id` + camelCase keys** (`firstName`, `imageUrl`, `phone`). The real API uses **string UUIDs + snake_case** (`first_name`, `image_url`, `phone_number`). Every `fromJson`/`toJson` would fail against the backend. | All models rebuilt to match the API schema. Old versions commented out. |
| 2 | **`api_constants.dart` belonged to a different project** (musicians / studios / bookings / chat) and `baseUrl` pointed at a stale IP `13.50.252.177:3000`. | Rewritten for the grocery API; `baseUrl` set to the Render URL. |
| 3 | **BloC migration ~0% functional.** Only `state`/`event` classes existed for `auth` & `store` — **no Bloc/Cubit classes, no repositories wired, no `BlocProvider`s.** `app.dart` was still `GetMaterialApp`. | Full feature-first BloC layer built; `app.dart` converted to `MaterialApp` + `MultiBlocProvider`. |
| 4 | **Auth model mismatch.** API auth is **`phone_number` + OTP → single JWT `token`** (no refresh token). The repo expected `access_token` + refresh and saved the wrong field. | `AuthRepository` rewritten to the real `request-otp` / `verify-otp` contract. |

### 🟠 Gaps (features that did not exist)

| # | Finding | Resolution |
|---|---------|------------|
| 5 | **No Paystack / payment integration.** Backend `/checkout` only records a `payment_method` enum (`card` / `bank_transfer` / `wallet`); there is **no payment initialize/verify endpoint in the API docs**. | Built an industry-standard, **server-verified** payment abstraction (`PaymentService`): app asks backend to *initialize*, opens Paystack, backend *verifies*. **The Paystack public key and the initialize/verify URLs are intentionally left blank in `lib/core/config/app_config.dart` for you to plug in.** |
| 6 | **No admin panel & no way to gate it.** API exposes admin endpoints but `/users/me` returns **no `role`/`is_admin` field**. | Same app, **role-gated**. `UserModel` carries a `role`; the app routes admins to the admin dashboard and customers to the store. Until the backend returns a role, see `AppConfig.adminRoleClaim` / fallback notes below. |

### 🟡 Medium / cleanup

| # | Finding | Resolution |
|---|---------|------------|
| 7 | `app_theme.dart` was entirely commented out — no unified theme. | Restored a single Material 3 theme keyed off `AppColors`. |
| 8 | GetX views force-unwrap fields the API never sends (`product.status!`, `product.isOrganic!`, `product.imageUrl!`). | UI made null-safe during migration. |
| 9 | Dead/commented service files (`api_factory.dart`, `api_client_provider.dart`, `auth_services.dart`, `token_*`) superseded by the custom package. | Left commented for reference; the package (`ApiClient`) is the single source of truth. |

---

## 🔌 Real API contract (verified from live Swagger)

Auth: **Bearer JWT**. Field naming is **snake_case**; ids are **string UUIDs**.

```
POST /auth/request-otp        { phone_number }                         -> { success, expires_at, dev_otp? }
POST /auth/verify-otp         { phone_number, otp }                    -> { success, token, user }
GET  /users/me                                                          -> User

GET  /products                ?category_id&page&limit                   -> [Product]
GET  /products/{id}                                                     -> Product
GET  /categories                                                        -> [Category]

GET  /cart                                                              -> Cart (+ items)
POST /cart/items              { product_id, quantity }
PATCH/DELETE /cart/items/{itemId}   { quantity }

POST /checkout                { address_id, payment_method, notes }     -> Order
GET  /orders                                                            -> [Order]
GET  /orders/{id}             |  PATCH /orders/{id}

GET/POST  /addresses          { street, city, state, postal_code, country, is_default }
PATCH/DELETE /addresses/{id}  | PATCH /addresses/{id}/default

# Admin
GET/POST  /products/admin/all { name, description, price, category_id, stock, image_url }
PATCH/DELETE /products/admin/{id}
GET/POST  /categories         { name, description, image_url }   | PATCH/DELETE /categories/{id}
GET/POST  /inventory/admin    { product_id, quantity }
GET/PATCH /inventory/admin/{productId}   { adjustment, reason }
GET  /orders/admin/all        | GET/PATCH /orders/admin/{id}   { status }
```

> **Note:** No `/payments/*` and no refresh-token endpoint exist in the current spec.
> Paystack verification endpoints must be added server-side; the client is already wired for them.

---

## 🏗️ Architecture (Flutter BLoC, feature-first)

```
lib/
  core/
    config/app_config.dart        # Paystack key + payment URLs (LEFT BLANK to fill in)
    di/locator.dart               # single ApiClient + repositories (get_it)
    responsive/responsive.dart    # breakpoints + helpers
  constants/                      # colors, theme, typography, api_constants
  models/                         # API-accurate models (String ids, snake_case)
  features/
    auth/        { data/ , bloc/ (session) , cubit/ (login,otp) , views/ }
    store/       { data/ , bloc/ , views/ }
    cart/        { data/ , cubit/ , views/ }
    checkout/    { data/ , payment/ , cubit/ , views/ }
    orders/      { data/ , cubit/ , views/ }
    profile/     { ... , address management }
    admin/       { data/ , cubit/ , views/ (dashboard, products, inventory, orders, categories) }
  routing/                        # route names + onGenerateRoute + AuthGate
  app.dart                        # MaterialApp + MultiBlocProvider
  main.dart                       # bootstrap (ApiClient, locator)
```

**Data flow (enforced):** `UI → Bloc/Cubit → Repository → ApiClient (flutter_api_services)`.
Blocs never touch `BuildContext`/`Navigator`; navigation & dialogs live in `BlocListener`.

---

## 💳 Paystack setup (what you must plug in)

Open `lib/core/config/app_config.dart` and fill:

```dart
static const String paystackPublicKey      = '';  // pk_live_... or pk_test_...
static const String paymentInitializePath  = '';  // e.g. '/payments/initialize'  (backend)
static const String paymentVerifyPath      = '';  // e.g. '/payments/verify'      (backend)
```

The flow is already implemented: **initialize (backend) → Paystack checkout → verify (backend) → place order**.
Leaving these blank keeps the app compiling and the rest of checkout testable.

---

## 🔐 Role gating

`UserModel.role` drives routing (`admin` vs `customer`). Until the backend returns a role on
`/users/me`, set the expected claim/field name in `AppConfig.adminRoleClaim`. For the demo you can
force a role via `AppConfig.devForceRole`.

---

## ✅ Migration progress

- [x] Audit + architecture documented
- [x] Foundation: api constants, config, DI (get_it), theme, responsive
- [x] Models rebuilt to API schema (String ids, snake_case, Equatable)
- [x] Auth (session + login + OTP) in BloC — `AuthBloc` + `LoginCubit` + `OtpCubit`
- [x] Store / products — `StoreBloc` (debounced search, category filter, pagination, offline cache)
- [x] Cart — `CartCubit` (app-wide, live badge)
- [x] Checkout + Paystack (server-verified) — `CheckoutCubit` + `PaymentService` + in-app web view
- [x] Orders — `OrdersCubit`
- [x] Profile + addresses — `AddressCubit`
- [x] Admin: dashboard, products (CRUD), inventory, orders (status), categories (CRUD)
- [x] App shell + role-based routing — `MaterialApp` + `AuthGate` (admin vs customer)
- [x] **All GetX removed**; `Navigator.push/pop` + constructor args throughout
- [x] Registration screen (name + email + phone → OTP; profile persisted local-first)
- [x] Edit profile — customer & farmer (`AuthRepository.updateProfile`, local-first)
- [x] Farmer **payout methods** (Bank / Mobile Money) — receive-money accounts, NOT customer cards
- [x] Admin **Settings** section (farmer identity, payouts, sign-out)
- [x] Order details screen (tap any order — customer & admin)
- [x] `flutter analyze` clean — 0 errors, 0 warnings (4 cosmetic `RadioListTile` deprecation infos)

### Frontend-ahead-of-backend (works now via local-first; backend dev swaps the source)
These hit endpoints declared in `api_constants.dart` but fall back to `shared_preferences`
so the demo is fully functional until the backend ships them:
- `PATCH /users/me` — profile updates (registration + edit profile).
- `/payouts` — farmer payout/settlement accounts (`PayoutRepository`, `_remoteEnabled=false`).
- `/auth/register` — optional; the unified OTP flow already creates accounts.

> **Payments policy:** customers never store cards in the app — Paystack handles card data for PCI
> compliance. The app only stores the **farmer's payout account** (where proceeds settle).

### Still to wire / verify before the demo
- Fill in `lib/core/config/app_config.dart`: Paystack public key + payment initialize/verify/callback URLs.
- Confirm backend returns a `role` (or `is_admin`) on `/users/me` so admin gating activates
  (use `AppConfig.devForceRole = 'admin'` to demo the dashboard meanwhile).
- Run against the live API on device/emulator (Render free tier cold-starts ~30–60s).
- Admin visual polish vs the Figma **Farm-House** file (structure matched; pixel pass pending).

Admin UI source: Figma Make **Farm-House** (`q051kt0fqWbKvvQynsuS7H`) — Login, Sidebar, Dashboard,
Orders, Farms, Customers, Payments, Settings. The app implements every section the **API supports**
(dashboard, products, inventory, orders, categories); Farms/Customers/Payments need backend
endpoints that don't exist in the current spec.

---

## 🚀 Run

```bash
flutter pub get
flutter run
```
