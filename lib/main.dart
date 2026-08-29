import 'media_item.dart';
import 'physical_book.dart';
import 'digital_book.dart';
import 'patron.dart';
import 'library_manager.dart';
import 'fine_calculator.dart';

void main() {
  final library = LibraryManager('Apex Knowledge Hub');

  // Adding items to catalog (Demonstrates Polymorphism & Inheritance)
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

  // Registering library patrons
  final patron1 = Patron(patronId: 'P-01', fullName: 'Sophia Martinez');
  final patron2 = Patron(patronId: 'P-02', fullName: 'Liam Johnson');
  library.registerPatron(patron1);
  library.registerPatron(patron2);

  // Display initial catalog
  library.showCatalog();

  // Checkout operations
  print('\n--- CHECKOUT OPERATIONS ---');
  library.checkoutMedia(mediaId: 'PB-101', patronId: 'P-01');
  library.checkoutMedia(mediaId: 'DB-201', patronId: 'P-02');
  library.checkoutMedia(mediaId: 'PB-101', patronId: 'P-02'); // Attempting to borrow already issued item

  // Patron status
  print('\n--- PATRON BORROW STATUS ---');
  patron1.displayIssuedItems();
  patron2.displayIssuedItems();

  // Search functionality
  print('\n--- SEARCH CATALOG: "Deep" ---');
  List<MediaItem> searchResults = library.filterCatalog('Deep');
  for (MediaItem item in searchResults) {
    item.showDetails();
  }

  // Return item and fine calculation
  print('\n--- RETURN & OVERDUE FINE CALCULATION ---');
  library.returnMedia(mediaId: 'PB-101', patronId: 'P-01');

  int daysOverdue = 5;
  double fineAmount = calculateFine(overdueDays: daysOverdue, dailyRate: 2.0);
  print('Overdue fine for $daysOverdue days: \$$fineAmount');

  // Updated catalog
  library.showCatalog();
}
