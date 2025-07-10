import '../models/ayah_boundary.dart';
import '../models/ayah_box.dart';

class QuranPageManager {
  // Singleton instance
  static final QuranPageManager _instance = QuranPageManager._internal();
  factory QuranPageManager() => _instance;
  QuranPageManager._internal();

  // Store boundaries keyed by page number
  final Map<int, List<AyahBox>> _pageBoundaries = {};

  // Get boundaries for a page
  List<AyahBox> getBoundaries(int pageNumber) {
    return _pageBoundaries[pageNumber] ?? [];
  }

  // Add a boundary to a page
  void addBoundary(int pageNumber, AyahBox boundary) {
    _pageBoundaries.putIfAbsent(pageNumber, () => []);
    _pageBoundaries[pageNumber]!.add(boundary);
  }

  // Remove a boundary from a page by index
  void removeBoundary(int pageNumber, int boundaryIndex) {
    final boundaries = _pageBoundaries[pageNumber];
    if (boundaries == null || boundaryIndex < 0 || boundaryIndex >= boundaries.length) {
      return;
    }
    boundaries.removeAt(boundaryIndex);
  }

  // Clear all boundaries on a page
  void clearPage(int pageNumber) {
    _pageBoundaries.remove(pageNumber);
  }

  // Save current boundaries as a named template
  final Map<String, Map<int, List<AyahBox>>> _templates = {};

  void saveTemplate(String name) {
    // Deep copy current data to template
    final templateData = <int, List<AyahBox>>{};
    _pageBoundaries.forEach((page, boundaries) {
      templateData[page] = List<AyahBox>.from(boundaries);
    });
    _templates[name] = templateData;
  }

  // Load template by name (returns map of page boundaries)
  Map<int, List<AyahBox>>? loadTemplate(String name) {
    final template = _templates[name];
    if (template == null) return null;
    return template;
  }
}

