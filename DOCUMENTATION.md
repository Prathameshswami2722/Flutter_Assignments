# Technical Documentation: Library & Media Resource Management System
**Course / Subject**: Flutter & Dart Application Development  
**Assignment**: Assignment 1 — Core Dart & OOP Implementation  
**Target Environment**: Dart SDK 3.x (Console CLI Application)  
**Author**: Prathamesh Swami  

---

## Table of Contents
1. [Executive Summary & Problem Formulation](#1-executive-summary--problem-formulation)
2. [Dart Language Fundamentals Deep Dive](#2-dart-language-fundamentals-deep-dive)
   - [2.1 Sound Null Safety & Static Type System](#21-sound-null-safety--static-type-system)
   - [2.2 Memory Management, Heap Allocation & Garbage Collection](#22-memory-management-heap-allocation--garbage-collection)
   - [2.3 Generic Collections: List & Map Internals](#23-generic-collections-list--map-internals)
   - [2.4 Functions, Parameter Bindings & Pure Utilities](#24-functions-parameter-bindings--pure-utilities)
   - [2.5 Control Flow, Branching & Looping Constructs](#25-control-flow-branching--looping-constructs)
3. [Object-Oriented Programming (OOP) & SOLID Architecture](#3-object-oriented-programming-oop--solid-architecture)
   - [3.1 The Four OOP Pillars in Action](#31-the-four-oop-pillars-in-action)
   - [3.2 Abstract Classes vs Interfaces vs Mixins in Dart](#32-abstract-classes-vs-interfaces-vs-mixins-in-dart)
   - [3.3 SOLID Principles Application](#33-solid-principles-application)
4. [System Architecture & Visual Diagrams](#4-system-architecture--visual-diagrams)
   - [4.1 Class Hierarchy Diagram](#41-class-hierarchy-diagram)
   - [4.2 Resource State Transition Diagram](#42-resource-state-transition-diagram)
   - [4.3 Checkout Sequence Diagram](#43-checkout-sequence-diagram)
5. [Time & Space Algorithmic Complexity Analysis](#5-time--space-algorithmic-complexity-analysis)
6. [Comprehensive Line-by-Line Code Breakdown](#6-comprehensive-line-by-line-code-breakdown)
   - [6.1 MediaItem (`lib/media_item.dart`)](#61-mediaitem-libmedia_itemdart)
   - [6.2 PhysicalBook (`lib/physical_book.dart`)](#62-physicalbook-libphysical_bookdart)
   - [6.3 DigitalBook (`lib/digital_book.dart`)](#63-digitalbook-libdigital_bookdart)
   - [6.4 Patron (`lib/patron.dart`)](#64-patron-libpatrondart)
   - [6.5 LibraryManager (`lib/library_manager.dart`)](#65-librarymanager-liblibrary_managerdart)
   - [6.6 Fine Calculator (`lib/fine_calculator.dart`)](#66-fine-calculator-libfine_calculatordart)
   - [6.7 Main Execution Script (`lib/main.dart`)](#67-main-execution-script-libmaindart)
7. [Edge Case & Exception Handling Matrix](#7-edge-case--exception-handling-matrix)
8. [Step-by-Step Execution Trace & State Matrix](#8-step-by-step-execution-trace--state-matrix)
9. [Console Verification & Output Analysis](#9-console-verification--output-analysis)
   - [9.1 Raw Terminal Text Output](#91-raw-terminal-text-output)
   - [9.2 Visual Execution Proof (Screenshot)](#92-visual-execution-proof-screenshot)
10. [Future Extensibility & Production Roadmap](#10-future-extensibility--production-roadmap)
11. [Conclusion](#11-conclusion)

---

## 1. Executive Summary & Problem Formulation

Modern library systems have evolved beyond physical bookshelves to encompass comprehensive digital ecosystems, lending both physical print materials and electronic media assets (e-books, audiobooks, research journals). 

The goal of this assignment is to model this dual-media library ecosystem through a **clean, modular, and minimal Dart console application**. The project serves as an end-to-end demonstration of core software engineering fundamentals using the Dart programming language, strictly adhering to object-oriented paradigms, sound type safety, modular decomposition, and clean code principles.

### Primary Learning Goals:
- Establishing a clean inheritance tree via an abstract base class (`MediaItem`) and polymorphic derived classes (`PhysicalBook`, `DigitalBook`).
- Leveraging Dart's constructor features, including required named parameters, default initializers, and `super` formal parameters.
- Implementing generic data structures (`List<T>`, `Map<K, V>`) to maintain catalogs and patron relationships.
- Employing control flow mechanisms (`for`, `while`, `for-in`, `if-else`) to search, validate, checkout, and return items.
- Designing pure mathematical helper routines for late fee computations.

---

## 2. Dart Language Fundamentals Deep Dive

```
+-------------------------------------------------------------------------+
|                           Dart SDK Runtime                              |
|  +------------------------+  +-------------------+  +----------------+  |
|  | Sound Null Safety Type |  | Generic Dynamic   |  | Garbage        |  |
|  | System (Compile-Time)  |  | Collections Heap  |  | Collector (GC) |  |
|  +------------------------+  +-------------------+  +----------------+  |
+-------------------------------------------------------------------------+
```

### 2.1 Sound Null Safety & Static Type System
Dart employs a **Sound Null Safety** type system. In Dart, types are non-nullable by default. A variable cannot contain `null` unless explicitly marked with a `?` quantifier.
- **Non-nullable Types**: `String id`, `int pageCount`, `bool isAvailable`. The Dart compiler guarantees that these variables will never produce null pointer exceptions at runtime.
- **Nullable Lookups**: In `LibraryManager.checkoutMedia`, patron lookups in a map can return `null` if the key does not exist. Hence, `Patron? patron = patrons[patronId];` safely captures the possibility of absence, requiring explicit null checks before accessing member properties.

### 2.2 Memory Management, Heap Allocation & Garbage Collection
In Dart, variables holding class instances store **references** pointing to objects allocated on the heap:
- When a `MediaItem` is checked out, a reference to that exact object is appended to `patron.activeBorrows`.
- Setting `targetItem.isAvailable = false` directly mutates the heap object. Because both the library `catalog` and the patron's `activeBorrows` list reference the exact same heap memory address, changes made during checkout are immediately reflected across the entire system without duplicating data.
- **Garbage Collection (GC)**: Dart utilizes a generational garbage collector consisting of a **Young Generation Scavenger** (for short-lived objects like loop indices and temporary strings) and an **Old Generation Mark-Sweep Collector** (for long-lived objects like `LibraryManager` and `Patron` instances).

### 2.3 Generic Collections: List & Map Internals
The system relies on two primary collection types from `dart:core`:
1. **`List<MediaItem>` (Dynamic Array)**:
   - Contiguous, resizable array.
   - Used for the central `catalog` and patron `activeBorrows`.
   - Provides $O(1)$ amortized append operations (`catalog.add(item)`).
2. **`Map<String, Patron>` (Hash Table)**:
   - Key-value mapping utilizing patron ID hashes.
   - Provides $O(1)$ average-time lookup for member validation during checkout and return transactions.

### 2.4 Functions, Parameter Bindings & Pure Utilities
The codebase illustrates modern Dart functional features:
- **Named Parameters**: All class constructors and multi-argument methods use `{required ...}` named parameters, preventing bugs caused by inverted positional arguments.
- **Default Arguments**: The fee calculator function `calculateFine({required int overdueDays, double dailyRate = 2.0})` declares a default `dailyRate` of `2.0`, allowing callers to omit the rate when the standard fee applies.
- **Pure Function**: `calculateFine` has no side effects—it depends solely on its inputs and deterministically returns a value.

### 2.5 Control Flow, Branching & Looping Constructs
Different loop constructs are deliberately used for their optimal use cases:
- **Index-based `for` loop**: In `showCatalog()`, an indexed `for` loop accesses elements by index (`catalog[i]`).
- **Condition-controlled `while` loop**: In `checkoutMedia()`, a `while` loop traverses the catalog until the target ID is matched or the end of the list is reached, allowing early loop termination.
- **Idiomatic `for-in` loop**: In `displayIssuedItems()` and `filterCatalog()`, `for-in` iteration cleanly traverses collections without managing explicit index pointers.

---

## 3. Object-Oriented Programming (OOP) & SOLID Architecture

```
                     +---------------------------------------+
                     |         4 Pillars of OOP              |
                     +---------------------------------------+
                     |  1. Abstraction (MediaItem Contract)  |
                     |  2. Inheritance (extends / super)     |
                     |  3. Polymorphism (Dynamic Dispatch)   |
                     |  4. Encapsulation (State Boundaries)  |
                     +---------------------------------------+
```

### 3.1 The Four OOP Pillars in Action

1. **Abstraction**:
   - Implemented via `abstract class MediaItem`. It defines the contract `void showDetails()` without committing to a concrete representation, hiding the formatting specifics of each medium from external consumers.
2. **Inheritance**:
   - `PhysicalBook` and `DigitalBook` use `extends MediaItem`. They inherit common attributes (`id`, `title`, `creator`, `isAvailable`) and invoke the superclass constructor using Dart's concise `super.id`, `super.title` syntax.
3. **Polymorphism**:
   - Subclasses override `showDetails()` with specialized output logic. When iterating through `List<MediaItem>`, the runtime dynamically dispatches the call to the appropriate subclass method without requiring explicit type casting (`is` / `as`).
4. **Encapsulation**:
   - `Patron` bundles the borrower's identity and list of borrowed media items, maintaining data integrity through methods like `displayIssuedItems()`.

### 3.2 Abstract Classes vs Interfaces vs Mixins in Dart

In Dart, every class implicitly defines an interface. Understanding how `abstract class`, `implements`, and `mixin` differ is critical:
- **`abstract class` (Used in our project)**: Allows defining shared state (fields `id`, `title`, `creator`, `isAvailable`), common constructor logic, and abstract method contracts (`showDetails()`). Subclasses extend it using `extends` and reuse base constructor initialization via `super`.
- **`implements` (Implicit Interface)**: Forces the implementing class to re-declare and re-implement every field and method from scratch without inheriting implementation or state.
- **`mixin`**: Enables horizontal code reuse across unrelated class hierarchies without creating a parent-child relationship (`class Book with Searchable`).

### 3.3 SOLID Principles Application

| Principle | Implementation in Project |
| :--- | :--- |
| **S — Single Responsibility** | Each class has one focused duty: `MediaItem` models resources, `Patron` models users, `LibraryManager` handles transactions, and `calculateFine` computes late fees. |
| **O — Open/Closed** | The system is open for extension (e.g., adding `AudioBook` or `Journal`) without modifying `MediaItem` or `LibraryManager`. |
| **L — Liskov Substitution** | Any subclass of `MediaItem` can be added to `catalog` and processed interchangeably without breaking application logic. |
| **I — Interface Segregation** | Abstract contracts are kept lean with minimal required methods (`showDetails()`). |
| **D — Dependency Inversion** | `LibraryManager` depends on the abstract `MediaItem` type, not on concrete `PhysicalBook` or `DigitalBook` implementations. |

---

## 4. System Architecture & Visual Diagrams

### 4.1 Class Hierarchy Diagram

```mermaid
classDiagram
    direction TB
    class MediaItem {
        <<abstract>>
        +String id
        +String title
        +String creator
        +bool isAvailable
        +showDetails()* void
    }
    class PhysicalBook {
        +int pageCount
        +String shelfLocation
        +showDetails() void
    }
    class DigitalBook {
        +String fileFormat
        +double fileSizeMB
        +showDetails() void
    }
    class Patron {
        +String patronId
        +String fullName
        +List~MediaItem~ activeBorrows
        +displayIssuedItems() void
    }
    class LibraryManager {
        +String branchName
        +List~MediaItem~ catalog
        +Map~String, Patron~ patrons
        +addMedia(MediaItem item) void
        +registerPatron(Patron patron) void
        +showCatalog() void
        +checkoutMedia(String mediaId, String patronId) bool
        +returnMedia(String mediaId, String patronId) bool
        +filterCatalog(String query) List~MediaItem~
    }

    MediaItem <|-- PhysicalBook : Inheritance
    MediaItem <|-- DigitalBook : Inheritance
    LibraryManager o-- MediaItem : Aggregates (catalog)
    LibraryManager o-- Patron : Aggregates (patrons map)
    Patron o-- MediaItem : References (activeBorrows)
```

### 4.2 Resource State Transition Diagram

```mermaid
stateDiagram-v2
    [*] --> Available : addMedia(item)
    Available --> Issued : checkoutMedia() [Success]
    Issued --> Issued : checkoutMedia() [Collision: Denied]
    Issued --> Available : returnMedia() [Success]
    Available --> [*]
```

### 4.3 Checkout Sequence Diagram

```mermaid
sequenceDiagram
    autonumber
    actor Caller as main()
    participant LM as LibraryManager
    participant P as Patron
    participant Item as MediaItem

    Caller->>LM: checkoutMedia(mediaId: "PB-101", patronId: "P-01")
    LM->>LM: Validate Patron in patrons map
    alt Patron Not Found
        LM-->>Caller: return false (Patron not registered)
    end
    LM->>LM: Search item in catalog (while loop)
    alt Item Not Found
        LM-->>Caller: return false (Item not in catalog)
    else Item Already Issued
        LM-->>Caller: return false (isAvailable == false)
    end
    LM->>Item: set isAvailable = false
    LM->>P: activeBorrows.add(targetItem)
    LM-->>Caller: return true (Success)
```

---

## 5. Time & Space Algorithmic Complexity Analysis

| Operation | Method / Function | Time Complexity | Space Complexity | Explanation |
| :--- | :--- | :---: | :---: | :--- |
| **Add Resource** | `LibraryManager.addMedia` | $O(1)$ amortized | $O(1)$ | Append operation on dynamic array (`List.add`). |
| **Register Patron** | `LibraryManager.registerPatron` | $O(1)$ average | $O(1)$ | Hash table key-value insertion (`Map[key] = val`). |
| **Display Catalog** | `LibraryManager.showCatalog` | $O(N)$ | $O(1)$ | Traverses all $N$ catalog items with dynamic dispatch. |
| **Checkout Media** | `LibraryManager.checkoutMedia` | $O(N)$ | $O(1)$ | $O(1)$ patron map lookup + $O(N)$ linear scan for item ID. |
| **Return Media** | `LibraryManager.returnMedia` | $O(K)$ | $O(1)$ | $K$ = number of items borrowed by patron ($K \ll N$). |
| **Filter Catalog** | `LibraryManager.filterCatalog` | $O(N \cdot M)$ | $O(R)$ | $N$ items, $M$ average string length, $R$ matched items. |
| **Calculate Fine** | `calculateFine` | $O(1)$ | $O(1)$ | Single arithmetic multiplication and comparison. |

---

## 6. Comprehensive Line-by-Line Code Breakdown

### 6.1 MediaItem (`lib/media_item.dart`)
```dart
abstract class MediaItem {
  String id;
  String title;
  String creator;
  bool isAvailable;

  MediaItem({
    required this.id,
    required this.title,
    required this.creator,
    this.isAvailable = true,
  });

  void showDetails();
}
```
- **Line 1 (`abstract class MediaItem`)**: Declares an abstract class that cannot be directly instantiated, establishing a base type for all library assets.
- **Lines 2–5 (`String id; String title; String creator; bool isAvailable;`)**: Declares non-nullable fields representing universal asset metadata.
- **Lines 7–12 (`MediaItem({...})`)**: Defines a generative constructor with named parameters. `id`, `title`, and `creator` are marked `required`, while `isAvailable` defaults to `true`.
- **Line 14 (`void showDetails();`)**: Declares an abstract method with no body, requiring every subclass to provide its own display implementation.

---

### 6.2 PhysicalBook (`lib/physical_book.dart`)
```dart
import 'media_item.dart';

class PhysicalBook extends MediaItem {
  int pageCount;
  String shelfLocation;

  PhysicalBook({
    required super.id,
    required super.title,
    required super.creator,
    required this.pageCount,
    required this.shelfLocation,
    super.isAvailable,
  });

  @override
  void showDetails() {
    String status = isAvailable ? 'Available' : 'Issued';
    print('[Physical Book] ID: $id | "$title" by $creator ($pageCount pages, Shelf: $shelfLocation) - Status: $status');
  }
}
```
- **Line 1 (`import 'media_item.dart';`)**: Imports the parent class definition.
- **Line 3 (`class PhysicalBook extends MediaItem`)**: Establishes inheritance between `PhysicalBook` and `MediaItem`.
- **Lines 4–5 (`int pageCount; String shelfLocation;`)**: Adds properties unique to physical print volumes.
- **Lines 7–14 (`PhysicalBook({...})`)**: Uses Dart's `super.parameter` syntax to forward base parameters directly to the `MediaItem` constructor while initializing local fields.
- **Lines 16–20 (`@override void showDetails()`)**: Implements the abstract contract, formatting output to include the book's page count and shelf location.

---

### 6.3 DigitalBook (`lib/digital_book.dart`)
```dart
import 'media_item.dart';

class DigitalBook extends MediaItem {
  String fileFormat;
  double fileSizeMB;

  DigitalBook({
    required super.id,
    required super.title,
    required super.creator,
    required this.fileFormat,
    required this.fileSizeMB,
    super.isAvailable,
  });

  @override
  void showDetails() {
    String status = isAvailable ? 'Available' : 'Issued';
    print('[Digital E-Book] ID: $id | "$title" by $creator ($fileFormat, ${fileSizeMB}MB) - Status: $status');
  }
}
```
- **Lines 4–5 (`String fileFormat; double fileSizeMB;`)**: Defines digital-specific fields (e.g., `EPUB`, `PDF`, and file size in megabytes).
- **Lines 16–20 (`@override void showDetails()`)**: Overrides `showDetails()` to present digital attributes instead of physical dimensions.

---

### 6.4 Patron (`lib/patron.dart`)
```dart
import 'media_item.dart';

class Patron {
  String patronId;
  String fullName;
  List<MediaItem> activeBorrows = [];

  Patron({
    required this.patronId,
    required this.fullName,
  });

  void displayIssuedItems() {
    print('Issued items for $fullName (ID: $patronId):');
    if (activeBorrows.isEmpty) {
      print('  (No active borrowed items)');
      return;
    }
    for (MediaItem item in activeBorrows) {
      print('  * ${item.title} [${item.id}]');
    }
  }
}
```
- **Lines 4–6**: Encapsulates user details and initializes an empty `List<MediaItem>` to track borrowed assets.
- **Lines 13–22 (`displayIssuedItems()`)**: Employs a guard clause (`if (activeBorrows.isEmpty)`) followed by a `for-in` loop over the polymorphic `activeBorrows` list.

---

### 6.5 LibraryManager (`lib/library_manager.dart`)
```dart
import 'media_item.dart';
import 'patron.dart';

class LibraryManager {
  String branchName;
  List<MediaItem> catalog = [];
  Map<String, Patron> patrons = {};

  LibraryManager(this.branchName);

  void addMedia(MediaItem item) {
    catalog.add(item);
  }

  void registerPatron(Patron patron) {
    patrons[patron.patronId] = patron;
  }

  void showCatalog() {
    print('\n================== $branchName CATALOG ==================');
    if (catalog.isEmpty) {
      print('Catalog is currently empty.');
      return;
    }
    for (int i = 0; i < catalog.length; i++) {
      catalog[i].showDetails();
    }
  }

  bool checkoutMedia({required String mediaId, required String patronId}) {
    Patron? patron = patrons[patronId];
    if (patron == null) {
      print('[ERROR] Patron with ID "$patronId" is not registered.');
      return false;
    }

    MediaItem? targetItem;
    int index = 0;
    while (index < catalog.length) {
      if (catalog[index].id == mediaId) {
        targetItem = catalog[index];
        break;
      }
      index++;
    }

    if (targetItem == null) {
      print('[ERROR] Media item "$mediaId" not found in catalog.');
      return false;
    }

    if (!targetItem.isAvailable) {
      print('[NOTICE] "${targetItem.title}" is already issued to someone else.');
      return false;
    }

    targetItem.isAvailable = false;
    patron.activeBorrows.add(targetItem);
    print('[SUCCESS] ${patron.fullName} borrowed "${targetItem.title}".');
    return true;
  }

  bool returnMedia({required String mediaId, required String patronId}) {
    Patron? patron = patrons[patronId];
    if (patron == null) {
      print('[ERROR] Patron with ID "$patronId" is not registered.');
      return false;
    }

    MediaItem? targetItem;
    for (MediaItem item in patron.activeBorrows) {
      if (item.id == mediaId) {
        targetItem = item;
        break;
      }
    }

    if (targetItem == null) {
      print('[ERROR] Patron does not have item "$mediaId" checked out.');
      return false;
    }

    targetItem.isAvailable = true;
    patron.activeBorrows.remove(targetItem);
    print('[SUCCESS] ${patron.fullName} returned "${targetItem.title}".');
    return true;
  }

  List<MediaItem> filterCatalog(String query) {
    List<MediaItem> matches = [];
    for (MediaItem item in catalog) {
      if (item.title.toLowerCase().contains(query.toLowerCase()) ||
          item.creator.toLowerCase().contains(query.toLowerCase())) {
        matches.add(item);
      }
    }
    return matches;
  }
}
```
- **Lines 6–7**: Declares storage: a generic `List` for catalog items and a `Map` for registered patrons.
- **Lines 19–27 (`showCatalog`)**: Iterates through the catalog using a traditional `for` loop and invokes polymorphic `showDetails()` on each item.
- **Lines 29–60 (`checkoutMedia`)**: 
  1. Validates patron existence via map lookup ($O(1)$).
  2. Scans the catalog for the target item using a `while` loop ($O(N)$).
  3. Checks `targetItem.isAvailable`. If already checked out, displays a notice and returns `false`.
  4. Mutates state: sets `targetItem.isAvailable = false` and appends it to `patron.activeBorrows`.
- **Lines 62–87 (`returnMedia`)**:
  1. Validates the patron and checks their `activeBorrows` list for the matching item ID.
  2. Reverts `targetItem.isAvailable = true` and removes it from `patron.activeBorrows`.
- **Lines 89–98 (`filterCatalog`)**: Case-insensitive keyword search across `title` and `creator` using a `for-in` loop.

---

### 6.6 Fine Calculator (`lib/fine_calculator.dart`)
```dart
double calculateFine({required int overdueDays, double dailyRate = 2.0}) {
  if (overdueDays <= 0) return 0.0;
  return overdueDays * dailyRate;
}
```
- Demonstrates default parameter binding (`dailyRate = 2.0`), non-negative guard condition, and mathematical computation.

---

### 6.7 Main Execution Script (`lib/main.dart`)
```dart
import 'media_item.dart';
import 'physical_book.dart';
import 'digital_book.dart';
import 'patron.dart';
import 'library_manager.dart';
import 'fine_calculator.dart';

void main() {
  final library = LibraryManager('Apex Knowledge Hub');

  // Polymorphism & Inheritance instantiation
  library.addMedia(PhysicalBook(
    id: 'PB-101',
    title: 'The Alchemist',
    creator: 'Paulo Coelho',
    pageCount: 208,
    shelfLocation: 'Section A, Rack 3',
  ));

  library.addMedia(DigitalBook(
    id: 'DB-201',
    title: 'Deep Work',
    creator: 'Cal Newport',
    fileFormat: 'EPUB',
    fileSizeMB: 3.8,
  ));

  library.addMedia(PhysicalBook(
    id: 'PB-102',
    title: 'Atomic Habits',
    creator: 'James Clear',
    pageCount: 320,
    shelfLocation: 'Section B, Rack 1',
  ));

  // Patron registration
  final patron1 = Patron(patronId: 'P-01', fullName: 'Sophia Martinez');
  final patron2 = Patron(patronId: 'P-02', fullName: 'Liam Johnson');
  library.registerPatron(patron1);
  library.registerPatron(patron2);

  // Initial catalog display
  library.showCatalog();

  // Checkout operations
  print('\n--- CHECKOUT OPERATIONS ---');
  library.checkoutMedia(mediaId: 'PB-101', patronId: 'P-01');
  library.checkoutMedia(mediaId: 'DB-201', patronId: 'P-02');
  library.checkoutMedia(mediaId: 'PB-101', patronId: 'P-02'); // Collision test

  // Patron status review
  print('\n--- PATRON BORROW STATUS ---');
  patron1.displayIssuedItems();
  patron2.displayIssuedItems();

  // Search
  print('\n--- SEARCH CATALOG: "Deep" ---');
  List<MediaItem> searchResults = library.filterCatalog('Deep');
  for (MediaItem item in searchResults) {
    item.showDetails();
  }

  // Return & Fine calculation
  print('\n--- RETURN & OVERDUE FINE CALCULATION ---');
  library.returnMedia(mediaId: 'PB-101', patronId: 'P-01');

  int daysOverdue = 5;
  double fineAmount = calculateFine(overdueDays: daysOverdue, dailyRate: 2.0);
  print('Overdue fine for $daysOverdue days: \$$fineAmount');

  // Updated catalog display
  library.showCatalog();
}
```
- Orchestrates the full lifecycle, testing successful checkouts, checkout collisions, patron reviews, catalog searches, returns, fine calculations, and inventory refreshes.

---

## 7. Edge Case & Exception Handling Matrix

| Scenario / Edge Case | Condition Checked | Handled Behavior | Resulting Status |
| :--- | :--- | :--- | :--- |
| **Unregistered Patron** | `patrons[patronId] == null` | Logs `[ERROR] Patron with ID not registered.` | Returns `false` |
| **Non-existent Media ID** | `targetItem == null` after loop | Logs `[ERROR] Media item not found in catalog.` | Returns `false` |
| **Item Already Borrowed** | `!targetItem.isAvailable` | Logs `[NOTICE] Item already issued to someone else.` | Returns `false` |
| **Returning Unheld Item** | Item ID not in `patron.activeBorrows` | Logs `[ERROR] Patron does not have item checked out.` | Returns `false` |
| **Zero / Negative Overdue** | `overdueDays <= 0` | Guard returns `0.0` with no penalty charged. | Returns `0.0` |
| **Empty Search Results** | `matches.isEmpty` | Returns empty `List<MediaItem>` gracefully. | Returns `[]` |

---

## 8. Step-by-Step Execution Trace & State Matrix

| Step | Operation | Target ID | Patron | Availability State | Active Borrows Count |
| :---: | :--- | :---: | :---: | :---: | :---: |
| **1** | System Boot & Population | All | — | PB-101: `true`, DB-201: `true`, PB-102: `true` | Sophia: 0, Liam: 0 |
| **2** | Checkout 1 | `PB-101` | Sophia (`P-01`) | PB-101 $\rightarrow$ `false` | Sophia: 1 (`PB-101`) |
| **3** | Checkout 2 | `DB-201` | Liam (`P-02`) | DB-201 $\rightarrow$ `false` | Liam: 1 (`DB-201`) |
| **4** | Checkout 3 (Collision) | `PB-101` | Liam (`P-02`) | PB-101 remains `false` (Denied) | Liam: 1 (`DB-201`) |
| **5** | Search `"Deep"` | `DB-201` | — | DB-201 is matched and displayed | Unchanged |
| **6** | Return | `PB-101` | Sophia (`P-01`) | PB-101 $\rightarrow$ `true` | Sophia: 0 |
| **7** | Calculate Overdue Fine | — | Sophia (`P-01`) | $5 \text{ days} \times \$2.0/\text{day} = \$10.0$ | Unchanged |

---

## 9. Console Verification & Output Analysis

### 9.1 Raw Terminal Text Output

```text
================== Apex Knowledge Hub CATALOG ==================
[Physical Book] ID: PB-101 | "The Alchemist" by Paulo Coelho (208 pages, Shelf: Section A, Rack 3) - Status: Available
[Digital E-Book] ID: DB-201 | "Deep Work" by Cal Newport (EPUB, 3.8MB) - Status: Available
[Physical Book] ID: PB-102 | "Atomic Habits" by James Clear (320 pages, Shelf: Section B, Rack 1) - Status: Available

--- CHECKOUT OPERATIONS ---
[SUCCESS] Sophia Martinez borrowed "The Alchemist".
[SUCCESS] Liam Johnson borrowed "Deep Work".
[NOTICE] "The Alchemist" is already issued to someone else.

--- PATRON BORROW STATUS ---
Issued items for Sophia Martinez (ID: P-01):
  * The Alchemist [PB-101]
Issued items for Liam Johnson (ID: P-02):
  * Deep Work [DB-201]

--- SEARCH CATALOG: "Deep" ---
[Digital E-Book] ID: DB-201 | "Deep Work" by Cal Newport (EPUB, 3.8MB) - Status: Issued

--- RETURN & OVERDUE FINE CALCULATION ---
[SUCCESS] Sophia Martinez returned "The Alchemist".
Overdue fine for 5 days: $10.0

================== Apex Knowledge Hub CATALOG ==================
[Physical Book] ID: PB-101 | "The Alchemist" by Paulo Coelho (208 pages, Shelf: Section A, Rack 3) - Status: Available
[Digital E-Book] ID: DB-201 | "Deep Work" by Cal Newport (EPUB, 3.8MB) - Status: Issued
[Physical Book] ID: PB-102 | "Atomic Habits" by James Clear (320 pages, Shelf: Section B, Rack 1) - Status: Available
```

### 9.2 Visual Execution Proof (Screenshot)

The image below demonstrates the live terminal execution of `dart run lib/main.dart`:

![Terminal Execution Output](assets/screenshot.png)

---

## 10. Future Extensibility & Production Roadmap

1. **Persistent Storage Layer**: Integrate `dart:io` with JSON serialization or local embedded databases (such as `Hive` or `sqflite`) to persist catalog and patron data across application restarts.
2. **Interactive CLI Shell**: Add a command-line interface loop (`stdin.readLineSync()`) allowing interactive catalog additions, checkouts, returns, and searches at runtime.
3. **Asynchronous Architecture**: Migrate repository interfaces to asynchronous signatures (`Future<bool>`, `Stream<MediaItem>`) for integration with cloud backends or REST APIs.
4. **Mixins & Interface Segregation**: Implement Dart mixins (e.g., `mixin Downloadable`, `mixin Searchable`) to add specialized behaviors across disparate media categories.

---

## 11. Conclusion

This project models a dual-media library system in Dart. By combining an abstract base class (`MediaItem`) with specialized subclasses (`PhysicalBook`, `DigitalBook`), sound null safety, and clean separation of concerns, the application demonstrates core Dart programming principles in a minimal, highly structured, and functional codebase.
