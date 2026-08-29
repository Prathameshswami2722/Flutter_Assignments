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
