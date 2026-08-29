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
