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
