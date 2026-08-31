# 🚀 Assignment 2: Dart Asynchronous Programming & Null Safety

A minimal, robust Dart program demonstrating **Sound Null Safety**, **Future**, **async/await**, sealed result types, and error handling when fetching and parsing mock API data.

---

## 🎯 Key Concepts Implemented

1. **Sound Null Safety**:
   - Distinction between nullable (`String?`, `double?`, `List<String>?`, `Map<String, dynamic>?`) and non-nullable types (`int`, `String`).
   - Null-coalescing operator (`??`) for fallback defaults.
   - Null-aware navigation operator (`?.`) for safe nested property and collection access.
   - Null-coalescing assignment (`??=`) for lazy configuration defaults.
   - `late final` fields for deferred, one-time initialization.
   - `Never` return type for unreturning error-throwing helper functions.

2. **Asynchronous Programming with `Future` & `async`/`await`**:
   - Simulated network latency using `Future.delayed`.
   - Sequential asynchronous scenario orchestration.
   - Batch fetching and processing.

3. **Sealed Class Result Hierarchy (`ApiResponse<T>`)**:
   - `ApiSuccess<T>`: Successful response carrying parsed model data and HTTP status code.
   - `ApiNotFound<T>`: Explicit 404 missing resource handling.
   - `ApiFailure<T>`: Error response capturing error message and HTTP failure status.

4. **Error & Exception Handling**:
   - Custom `NetworkException` with HTTP status code tracking.
   - Comprehensive `try/catch` and `on NetworkException` blocks.

5. **Higher-Order Generic Functions & Closures**:
   - Generic item transformer (`transformItems<T, R>`).
   - Stateful closure logging tracker (`createLogTracker`).

---

## 📁 Architecture & File Structure

```
assignmentss_2/
├── lib/
│   ├── main.dart               # Main entry point
│   ├── service_controller.dart # Scenario orchestrator & presenter
│   ├── user_account.dart       # Null-safe UserAccount model
│   ├── network_service.dart    # Mock API service with simulated network delays
│   ├── api_response.dart       # Sealed ApiResponse<T> hierarchy
│   ├── exceptions.dart         # Custom NetworkException & Never helper
│   └── data_processor.dart     # Generic transformation & stateful closure tracker
└── test/
    └── account_test.dart       # Comprehensive unit tests
```

---

## 🧪 Demonstration Scenarios

1. **Scenario 1**: Fetch complete user account (ID: 101) with full fields.
2. **Scenario 2**: Fetch partial profile (ID: 102) with missing/null optional fields safely falling back.
3. **Scenario 3**: Non-existent resource (ID: 404) returning `ApiNotFound`.
4. **Scenario 4**: Server error simulation (ID: 500) caught and handled gracefully via `ApiFailure`.
5. **Scenario 5**: Batch async catalog fetching with generic transformation and `??=` null assignment.

---

## 🏃 How to Run

### Run the Console Program:
```bash
cd assignmentss_2
dart run lib/main.dart
```

### Run Unit Tests:
```bash
flutter test test/account_test.dart
```
