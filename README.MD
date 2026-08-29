# 📚 Library & Media Resource Management System
### Dart Console Application — Assignment 1

An Object-Oriented Dart console application demonstrating core software engineering principles in Dart: Variables, Control Structures, Loops, Functions, Generic Collections, and OOP with Inheritance and Polymorphism.

---

## 🎯 Assignment Overview & Objectives

This project models a modern hybrid library (handling both physical and digital media resources) using clean, minimal, and modular Dart code.

### Core Dart Concepts Demonstrated:
1. **Variables & Static Typing**: `String`, `int`, `double`, `bool`, `List<MediaItem>`, `Map<String, Patron>`.
2. **Object-Oriented Programming (OOP)**:
   - **Abstraction**: Abstract base class `MediaItem` defining the common contract `showDetails()`.
   - **Inheritance**: `PhysicalBook` and `DigitalBook` subclassing `MediaItem` using `extends` and `super(...)`.
   - **Polymorphism**: Dynamic dispatch via `@override` on `showDetails()`.
   - **Encapsulation**: State management for resource availability and patron borrows.
3. **Functions**:
   - Named parameters with `required`.
   - Optional parameters with default values (`dailyRate = 2.0`).
   - Strongly-typed return values (`bool`, `double`, `List<MediaItem>`).
4. **Control Flow & Loops**:
   - `for` loop for indexed inventory listing.
   - `while` loop for sequential search during checkout.
   - `for-in` loop for collection iteration (active borrows and keyword filtering).
   - `if-else` branching for robust business logic and error handling.

---

## 📁 Project Architecture & File Hierarchy

```
Assignments/
├── pubspec.yaml            # Dart package configuration
├── README.md               # Quickstart guide & documentation
├── DOCUMENTATION.md        # Comprehensive multi-page technical breakdown
├── DOCUMENTATION.docx      # Formatted Word document for submission
├── assets/
│   └── screenshot.png      # Terminal execution screenshot
└── lib/
    ├── media_item.dart      # Abstract base class: MediaItem
    ├── physical_book.dart   # Subclass: PhysicalBook (pages, shelf location)
    ├── digital_book.dart    # Subclass: DigitalBook (file format, size in MB)
    ├── patron.dart          # Patron entity tracking active checkouts
    ├── library_manager.dart # Library controller managing catalog, checkouts & returns
    ├── fine_calculator.dart # Utility function for overdue late fee computation
    └── main.dart            # Main executable script demonstrating operations
```

---

## 🏗️ Class Hierarchy Diagram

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
        +addMedia(MediaItem) void
        +registerPatron(Patron) void
        +showCatalog() void
        +checkoutMedia(String, String) bool
        +returnMedia(String, String) bool
        +filterCatalog(String) List~MediaItem~
    }

    MediaItem <|-- PhysicalBook : extends
    MediaItem <|-- DigitalBook : extends
    LibraryManager o-- MediaItem : contains catalog
    LibraryManager o-- Patron : manages members
    Patron o-- MediaItem : borrows
```

---

## 🚀 Getting Started & Execution

### Prerequisites
Ensure the [Dart SDK](https://dart.dev/get-dart) is installed (`dart --version`).

### Run the Application

```bash
cd Assignments
dart run lib/main.dart
```

---

## 🖥️ Console Execution Output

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

### 📸 Execution Screenshot

![Terminal Execution Output](assets/screenshot.png)

---

## 📖 In-Depth Documentation

For full technical explanations, line-by-line code breakdowns, design rationale, and concept discussions, please refer to [DOCUMENTATION.md](file:///Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/Assignments/DOCUMENTATION.md) and [DOCUMENTATION.docx](file:///Users/prathameshswami/Desktop/Flutter%2012.00.43%E2%80%AFAM/Assignments/DOCUMENTATION.docx).
