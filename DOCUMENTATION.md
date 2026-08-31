# 📄 ASSIGNMENT 2: TECHNICAL DOCUMENTATION
### *Asynchronous Programming, Future, Sound Null Safety & Mock API Error Handling in Dart*

---

## 1. Executive Summary & Core Objectives
Modern mobile and web applications rely heavily on asynchronous network communication to fetch remote data without freezing user interfaces. This project presents a production-grade, highly modular Dart console program demonstrating:
- **Sound Null Safety** (compile-time null guarantees, nullable types, null-coalescing, null-aware navigation, `late final`, and `Never`).
- **Asynchronous Architecture** (`Future`, `Future.delayed`, `async`/`await`).
- **Sealed Class Result Monad** (`ApiResponse<T>` with exhaustive Dart 3 pattern matching).
- **Graceful Error Handling** (404 Not Found, 500 Internal Server Error, custom `NetworkException`).
- **Higher-Order Functions & Closures** (generic transformers, stateful logging closures).

---

## 2. Theoretical Concepts & Dart Architecture

### 2.1 Sound Null Safety System
Dart 3 enforces Sound Null Safety, guaranteeing at compile time that non-nullable variables cannot evaluate to null. This eliminates the infamous `NullPointerException`.
- **Nullable Types (`Type?`)**: Variables that can either hold a valid instance or `null` (`String?`, `double?`, `List<String>?`).
- **Null-Coalescing Operator (`??`)**: Safe fallback defaults (`bio ?? '[No bio available]'`).
- **Null-Aware Navigation (`?.`)**: Invokes properties only if the receiver is non-null (`tags?.length ?? 0`).
- **Null-Coalescing Assignment (`??=`)**: Assigns a value only if the target is currently null.
- **Late Final Initialization (`late final`)**: Deferred, one-time initialization preserving immutability.
- **Never Return Type**: Indicates functions that unconditionally throw exceptions and never return.

### 2.2 Asynchronous Concurrency & Event Loop
Dart runs single-threaded code driven by an Event Loop with two queues (Event Queue & Microtask Queue). Non-blocking network calls return a `Future<T>`, which completes asynchronously when data arrives. The `async` and `await` keywords make asynchronous code read cleanly as synchronous pipelines.

### 2.3 Sealed Result Pattern (Type-Safe Monad)
Instead of returning nullable values or throwing uncaught runtime exceptions across layers, we use a sealed hierarchy:
```dart
sealed class ApiResponse<T> {}
class ApiSuccess<T> extends ApiResponse<T> { final T data; final int statusCode; ... }
class ApiNotFound<T> extends ApiResponse<T> { final String message; ... }
class ApiFailure<T> extends ApiResponse<T> { final String errorMessage; final int? statusCode; ... }
```
Dart 3 pattern matching in `switch` statements ensures exhaustive handling at compile-time.

---

## 3. System Architecture & Modular File Breakdown

| File Name | Core Responsibilities | Demonstrated Dart Concepts |
|---|---|---|
| [`lib/user_account.dart`](file:///Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/assignmentss_2/lib/user_account.dart) | Domain entity model with safe deserialization | Sound null safety, `String?`, `late final`, factory constructor `fromMap`, `??` fallback |
| [`lib/api_response.dart`](file:///Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/assignmentss_2/lib/api_response.dart) | Sealed class result hierarchy modeling API outcomes | `sealed class ApiResponse<T>`, `ApiSuccess`, `ApiNotFound`, `ApiFailure` |
| [`lib/network_service.dart`](file:///Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/assignmentss_2/lib/network_service.dart) | Simulates remote HTTP API endpoints with latency & mock DB | `Future<ApiResponse<T>>`, `Future.delayed`, simulated 404/500 scenarios, `async`/`await` |
| [`lib/exceptions.dart`](file:///Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/assignmentss_2/lib/exceptions.dart) | Custom network exceptions & termination helpers | `class NetworkException implements Exception`, `Never raiseNetworkError` |
| [`lib/data_processor.dart`](file:///Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/assignmentss_2/lib/data_processor.dart) | Higher-order functional tools & closure tracking | Generics `<T, R>`, `Function(T) mapping`, stateful closures |
| [`lib/service_controller.dart`](file:///Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/assignmentss_2/lib/service_controller.dart) | Scenario orchestrator executing all 5 async test cases | `async`/`await`, Dart 3 exhaustive switch pattern matching |
| [`lib/main.dart`](file:///Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/assignmentss_2/lib/main.dart) | Application entry point | Top-level `async main()` function triggering `ServiceController` |

---

## 4. Key Implementation Code

### Null-Safe Model Deserialization (`user_account.dart`)
```dart
factory UserAccount.fromMap(Map<String, dynamic> map) {
  return UserAccount(
    id: map['id'] is int ? map['id'] as int : int.parse(map['id'].toString()),
    fullName: (map['name'] as String?) ?? 'Guest User',
    email: (map['email'] as String?) ?? 'unknown@domain.com',
    bio: map['bio'] as String?,
    contactNumber: map['contactNumber'] as String?,
    score: (map['score'] as num?)?.toDouble(),
    tags: (map['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
    settings: map['settings'] as Map<String, dynamic>?,
  );
}
```

### Exhaustive Pattern Matching Controller (`service_controller.dart`)
```dart
void _displayAccountResult(ApiResponse<UserAccount> result) {
  switch (result) {
    case ApiSuccess(:final data, :final statusCode):
      print('  [STATUS: $statusCode OK] Account data fetched & parsed safely:');
      data.printSummary();
    case ApiNotFound(:final message):
      print('  [STATUS: 404 NOT FOUND] $message');
    case ApiFailure(:final errorMessage, :final statusCode):
      print('  [STATUS: ${statusCode ?? "ERROR"}] Error Handled Gracefully:');
      print('  Details: $errorMessage');
  }
}
```

---

## 5. Demonstration Scenarios & Execution Analysis

1. **Scenario 1: Complete User Account (ID: 101)**
   - Fetches fully-populated record (*Aarav Sharma*).
   - Successfully extracts bio, rating, tags list, and nested settings map without null fallbacks.
2. **Scenario 2: Partial Profile with Null Fields (ID: 102)**
   - Fetches profile with null optional fields (*Sneha Patel*).
   - Evaluates `??` fallbacks gracefully displaying `[No bio available]`, `No Rating ⭐`, and `Theme: Default Dark` without null errors.
3. **Scenario 3: Non-Existent Account (ID: 404 / Not Found)**
   - Simulates server lookup returning null.
   - Handled cleanly as `ApiNotFound` with a friendly user message.
4. **Scenario 4: Server Error Simulation (ID: 500 / Exception)**
   - Simulates a database timeout throwing `NetworkException`.
   - Caught by service try/catch block and packaged into `ApiFailure(statusCode: 500)` without crashing the runtime.
5. **Scenario 5: Batch Async Fetching & Generic Transform**
   - Fetches product/service list and maps items using `transformItems<T, R>`.
   - Demonstrates `??=` assignment for default billing configuration.

---

## 6. Execution Proof & Verified Terminal Output

The application was executed in terminal via `dart run lib/main.dart` and tested through `flutter test test/account_test.dart` (5/5 tests passing, 0 linter issues).

![Figure 1: Verified Terminal Output of Dart Async, Future & Null Safety Program (Assignment 2)](/Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/assignmentss_2/Screenshot%202026-08-31%20at%2010.45.43%E2%80%AFPM.png)
