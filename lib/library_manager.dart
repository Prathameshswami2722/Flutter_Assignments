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
