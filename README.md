# Orbit Mutual Fund — Personal Investment Tracker (Flutter Prototype)

A production-grade Flutter mutual fund investment tracker built with **Flutter 3.47.6**, **BLoC / Cubit (`flutter_bloc`)**, and **Clean Architecture**.

## Demo Credentials
- **Username:** `demo.investor`
- **Password:** `Demo@1234`

---

## Project Overview

The application simulates a realistic mutual fund investor experience across 7 screens:

| ID | Screen | Location | Key Capabilities |
| :--- | :--- | :--- | :--- |
| **SCR-01** | Login | Outside Main Shell | Input sanitization, regex/length validation, password visibility toggle, keyboard flow, duplicate submit lock, safe error mapping |
| **SCR-02** | Home Dashboard | Home Tab (Root) | Concurrent independent loading for Portfolio Summary (+ 1Y dual-series chart & touch tooltips), Quick Actions, Asset Allocation doughnut chart, Active SIPs (with 7-day "Due soon" badge & detail bottom sheet), Recent Transactions (latest 5), privacy mask, pull-to-refresh |
| **SCR-03** | Transaction History | Home Tab Stack | Infinite scroll pagination (page size 10), duplicate-request guard, Type & Status filter chips, bottom Retry on next-page failure, pull-to-refresh |
| **SCR-04** | Transaction Details | Home Tab Stack | Full details, null-safe handling (`Awaiting allotment` for `PENDING`, error banner for `FAILED`), verbatim charges & net amount, copy Transaction ID, share receipt, vertical status timeline |
| **SCR-05** | Portfolio | Portfolio Tab (Root) | Summary header, category filters, client-side sorting (Value, Returns %, Name), holdings list with `SIP active` tag |
| **SCR-06** | Scheme Details | Portfolio Tab Stack | Plan/Option/Riskometer badges, My Holding metrics (4-decimal NAV, 3-decimal units), conditional Active SIP card, Fund Info |
| **SCR-07** | Returns Calculator | Calculator Tab (Root) | Pure Dart SIP & Lumpsum formulas, per-mode input persistence, synchronized sliders, live validation, doughnut chart, year-wise growth table |

---

## Architecture & Design Diagrams

The app enforces strict **Clean Architecture** separation across three layers per feature (`domain`, `data`, `presentation`), with zero business logic inside UI widgets.

### Layered Clean Architecture

```mermaid
flowchart TB
    subgraph Presentation["Presentation Layer (Widgets + BLoC / Cubit)"]
        UI["Pages & Reusable Widgets"]
        BLoC["AuthBloc / HomeBloc / PortfolioBloc / TxnBlocs / CalculatorCubit"]
    end

    subgraph Domain["Domain Layer (Pure Dart)"]
        UC["Use Cases & ReturnsCalculator"]
        ENT["Immutable Entities"]
        REPO_INT["Repository Contracts (Interfaces)"]
    end

    subgraph Data["Data Layer"]
        REPO_IMPL["Repository Implementations"]
        MODELS["JSON Models"]
        API["ApiClient (Dio + MockApiInterceptor)"]
        SEC["SecureStorageService (flutter_secure_storage)"]
        CACHE["EncryptedCacheService (Hive + AES-256)"]
    end

    UI --> BLoC
    BLoC --> UC
    UC --> REPO_INT
    REPO_IMPL -.implements.-> REPO_INT
    REPO_IMPL --> MODELS
    REPO_IMPL --> API
    REPO_IMPL --> SEC
    REPO_IMPL --> CACHE
```

### Navigation & Nested Tab Stacks

```mermaid
flowchart LR
    LOGIN["SCR-01 Login"] -->|"Replace Stack on Auth"| SHELL["Main Shell (3-Tab IndexedStack + PopScope)"]
    SHELL -->|"Tab 0"| HOME["SCR-02 Home Dashboard"]
    HOME -->|"View All"| TXN_LIST["SCR-03 Transaction History"]
    HOME -->|"Tap Row"| TXN_DET["SCR-04 Transaction Details"]
    TXN_LIST -->|"Tap Row"| TXN_DET

    SHELL -->|"Tab 1"| PORT["SCR-05 Portfolio Holdings"]
    PORT -->|"Tap Holding"| SCH_DET["SCR-06 Scheme Details"]

    SHELL -->|"Tab 2"| CALC["SCR-07 Returns Calculator"]
```

### Concurrent Dashboard & Offline Encrypted Cache Flow

```mermaid
sequenceDiagram
    participant UI as HomeDashboardPage
    participant Bloc as HomeBloc
    participant Repo as Repositories
    participant Dio as ApiClient + MockApiInterceptor
    participant Hive as EncryptedCacheService (AES-256)

    UI->>Bloc: HomeStarted
    par Concurrent Requests
        Bloc->>Repo: getPortfolioDashboard()
        Bloc->>Repo: getActiveSips()
        Bloc->>Repo: getTransactions(page: 1, limit: 5)
    end
    Repo->>Dio: GET /portfolio/summary, /sips/active, /transactions
    alt Online 200 OK
        Dio-->>Repo: JSON payload
        Repo->>Hive: Write AES-256 encrypted JSON
        Repo-->>Bloc: Domain Entity (isFromCache: false)
    else Network Offline
        Dio-->>Repo: NetworkException
        Repo->>Hive: Read encrypted cache
        Hive-->>Repo: Cached JSON (if present)
        Repo-->>Bloc: Domain Entity (isFromCache: true)
    end
```

---

## Folder Structure

```text
lib/
  main.dart
  app.dart
  core/
    constants/        # Brand colors, centralized strings, API paths & timeouts
    di/               # GetIt service locator registrations
    error/            # Typed AppExceptions, domain Failures, shared ErrorMapper
    network/          # Dio ApiClient, MockApiInterceptor, MockData, cache fallback helper
    security/         # SecureStorageService, EncryptedCacheService (AES-256 Hive), InputSanitizer
    theme/            # Light & Dark Material 3 themes + ThemeCubit
    utils/            # Formatters (Indian grouping, dates, NAV/units, enum labels) & safe AppLogger
    widgets/          # Shared Loading skeletons, Error cards, Empty states, Offline banner
  features/
    auth/             # Login & session lifecycle
    shell/            # MainShellPage (IndexedStack + per-tab Navigators + PopScope) & NavigationCubit
    home/             # Dashboard summary, performance chart, quick actions, allocation, SIPs
    transactions/     # Paginated transaction history, transaction details, shared TransactionRow
    portfolio/        # Holdings list (filter & sort) and scheme details
    calculator/       # Pure Dart ReturnsCalculator, CalculatorCubit, UI with sliders & breakdown table
```

---

## Mock API Specification

Requests go through `ApiClient` (`Dio`) and `MockApiInterceptor` with realistic latency (350 ms), Bearer token injection, and consistent fictional **Orbit Mutual Fund** data:

| Endpoint | Method | Query / Body | Notes |
| :--- | :--- | :--- | :--- |
| `/auth/login` | `POST` | `{ username, password }` | Validates `demo.investor` / `Demo@1234`, returns `401` otherwise |
| `/portfolio/summary` | `GET` | — | Returns investor info, summary, 12-month performance points, asset allocation |
| `/sips/active` | `GET` | — | Returns 3 active SIPs sorted by `nextInstalmentDate` (one within 7 days) |
| `/transactions` | `GET` | `page`, `limit`, `type`, `status` | 22 total records (newest first) including `PENDING` & `FAILED` |
| `/transactions/{id}` | `GET` | — | Returns full receipt, charges, bank info, status history, or `404` |
| `/portfolio/holdings` | `GET` | — | Returns summary + 4 holdings across 2 folios |
| `/portfolio/schemes/{code}` | `GET` | `folioNumber` | Returns holding metrics, fund info, optional `activeSip`, or `404` |

### Built-in Demo Network Simulation
Tap the **tune icon** (`Network simulation`) in the Home AppBar to simulate:
- **Offline Mode** (verifies AES-256 encrypted Hive cache fallback + offline banner)
- **Single-Endpoint Failure** (verifies isolated section error + Retry while other Home sections render)
- **Server 503** (verifies graceful error states & Retry across screens)

---

## Security & Offline Storage Design

1. **Secure Token & Key Storage (`flutter_secure_storage`)**: Auth tokens, session expiry, and the 256-bit Hive AES encryption key are stored in platform-backed secure storage — never `SharedPreferences`.
2. **Encrypted Financial Cache (`HiveAesCipher`)**: Portfolio summaries, holdings, SIPs, scheme details, and paginated transaction responses are encrypted at rest using AES-256 before writing to Hive.
3. **Zero Sensitive Logging**: `AppLogger` never logs credentials, tokens, financial amounts, or payloads.
4. **Input Sanitization**: `InputSanitizer` strips control characters, trims whitespace, and enforces strict length/character validation before inputs reach repositories or calculators.

---

## Libraries & Design Decisions

- **`flutter_bloc` & `equatable`**: Predictable unidirectional state transitions with explicit Loading/Success/Empty/Error modeling.
- **`dio`**: Typed timeouts, request interceptors for auth headers, and mock REST adapter isolation.
- **`fl_chart`**: Interactive dual-series performance line chart with touch tooltips and asset allocation / calculator doughnut charts.
- **`get_it`**: Clean dependency inversion across layers.
- **`flutter_secure_storage` + `hive_flutter`**: Encrypted offline persistence without plaintext financial files.
- **`share_plus`**: Native receipt sharing on Transaction Details.
- **Calculator Update Strategy**: Results update **live** on every valid input/slider change, while invalid inputs immediately hide results and show inline errors (`CAL-03`, `CAL-04`).

---

## How to Run & Test

```bash
# Install dependencies
flutter pub get

# Static analysis
flutter analyze

# Run all unit, BLoC, and widget tests
flutter test

# Run the application on an emulator or device
flutter run
```

### Test Coverage Summary
- `test/features/calculator/returns_calculator_test.dart`: Verifies all 6 SIP & Lumpsum reference test cases from Section 3.8 plus input validation edge cases.
- `test/core/formatters_and_sanitizer_test.dart`: Verifies Indian Rupee digit grouping, signed percentages, 4-decimal NAV, 3-decimal units, enum fallbacks, and login sanitization/validation.
- `test/features/auth/auth_repository_and_bloc_test.dart`: Unit tests for `AuthRepositoryImpl` (secure token storage, 401 mapping, logout cleanup) and `AuthBloc` (`bloc_test`).
- `test/features/home/home_bloc_and_repo_test.dart`: Verifies encrypted offline cache fallback and `HomeBloc` concurrent independent section state transitions & isolated retry.
- `test/features/transactions/transaction_history_bloc_test.dart`: Verifies pagination, duplicate-page guard, and preserving rows when page 2 fails.
- `test/widget_test.dart` & `test/features/home/home_dashboard_widget_test.dart`: Widget tests for Login validation/password-clear behavior and Home Dashboard partial failure rendering.
