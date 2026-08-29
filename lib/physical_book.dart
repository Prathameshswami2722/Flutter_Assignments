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
