import '../models/ayah_box.dart';

class TemplateManager {
  static Map<String, List<AyahBox>> templates = {};

  static void saveTemplate(String templateName, List<AyahBox> boundaries) {
    templates[templateName] = boundaries;
  }

  static List<AyahBox>? applyTemplate(String templateName, int pageNumber) {
    final template = templates[templateName];
    if (template == null) return null;

    // Optionally, you can adjust coordinates here based on pageNumber if needed
    return template;
  }
}
