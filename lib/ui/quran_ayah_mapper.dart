import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // for rootBundle
import '../models/ayah_boundary.dart';
import '../models/ayah_box.dart';
import '../ui/ayah_canvas_painter.dart';

class QuranAyahMapper extends StatefulWidget {
  const QuranAyahMapper({super.key});

  @override
  State<QuranAyahMapper> createState() => _QuranAyahMapperState();
}

class _QuranAyahMapperState extends State<QuranAyahMapper> {
  ui.Image? backgroundImage;
  List<AyahBox> ayahBoundaries = [];
  int currentAyahNumber = 1;

  Offset? startPoint;
  Offset? currentPoint;
  bool isDrawing = false;

  int? selectedBoundaryIndex;

  double scaleFactor = 1.0;
  Offset panOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final data = await rootBundle.load('assets/images/quran_page.png'); // make sure you have this image in pubspec.yaml
    final bytes = data.buffer.asUint8List();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();

    setState(() {
      backgroundImage = frame.image;
      ayahBoundaries.clear();
      currentAyahNumber = 1;
      selectedBoundaryIndex = null;
      scaleFactor = 1.0;
      panOffset = Offset.zero;
    });
  }

  String _generateAudioUrl(int surah, int ayah) {
    final surahStr = surah.toString().padLeft(3, '0');
    final ayahStr = ayah.toString().padLeft(3, '0');
    return 'https://verses.quran.com/Abdul_Basit/Murattal/mp3/$surahStr$ayahStr.mp3';
  }

  void _addBoundary() {
    if (startPoint == null || currentPoint == null) return;

    final rect = Rect.fromPoints(startPoint!, currentPoint!);

    final boundary = AyahBox(
      surah: 1,
      ayah: currentAyahNumber,
      x: rect.left,
      y: rect.top,
      width: rect.width,
      height: rect.height,
      text: 'Surah 1, Ayah $currentAyahNumber',
      audio: _generateAudioUrl(1, currentAyahNumber),
    );

    setState(() {
      ayahBoundaries.add(boundary);
      currentAyahNumber++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quran Ayah Mapper'),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: () => setState(() => scaleFactor *= 1.2),
            tooltip: 'Zoom In',
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: () => setState(() => scaleFactor /= 1.2),
            tooltip: 'Zoom Out',
          ),
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => setState(() {
              ayahBoundaries.clear();
              currentAyahNumber = 1;
            }),
            tooltip: 'Clear All',
          ),
        ],
      ),
      body: Row(
        children: [
          // Left panel with list
          Container(
            width: 300,
            color: Colors.grey[100],
            child: ListView.builder(
              itemCount: ayahBoundaries.length,
              itemBuilder: (context, index) {
                final boundary = ayahBoundaries[index];
                return ListTile(
                  selected: selectedBoundaryIndex == index,
                  title: Text('Ayah ${boundary.ayah}'),
                  subtitle: Text(
                    'x:${boundary.x.toStringAsFixed(1)} y:${boundary.y.toStringAsFixed(1)}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        ayahBoundaries.removeAt(index);
                        if (selectedBoundaryIndex == index) {
                          selectedBoundaryIndex = null;
                        } else if (selectedBoundaryIndex != null && selectedBoundaryIndex! > index) {
                          selectedBoundaryIndex = selectedBoundaryIndex! - 1;
                        }
                      });
                    },
                  ),
                  onTap: () {
                    setState(() {
                      selectedBoundaryIndex = selectedBoundaryIndex == index ? null : index;
                    });
                  },
                );
              },
            ),
          ),

          // Right panel with canvas
          Expanded(
            child: Container(
              color: Colors.white,
              child: backgroundImage == null
                  ? const Center(child: CircularProgressIndicator())
                  : GestureDetector(
                onPanStart: (details) {
                  final localPos = details.localPosition;
                  final adjusted = Offset(
                    (localPos.dx - panOffset.dx) / scaleFactor,
                    (localPos.dy - panOffset.dy) / scaleFactor,
                  );
                  setState(() {
                    startPoint = adjusted;
                    currentPoint = adjusted;
                    isDrawing = true;
                  });
                },
                onPanUpdate: (details) {
                  if (!isDrawing) return;
                  final localPos = details.localPosition;
                  final adjusted = Offset(
                    (localPos.dx - panOffset.dx) / scaleFactor,
                    (localPos.dy - panOffset.dy) / scaleFactor,
                  );
                  setState(() {
                    currentPoint = adjusted;
                  });
                },
                onPanEnd: (details) {
                  if (isDrawing) {
                    _addBoundary();
                  }
                  setState(() {
                    isDrawing = false;
                    startPoint = null;
                    currentPoint = null;
                  });
                },
                child: CustomPaint(
                  painter: AyahCanvasPainter(
                    backgroundImage: backgroundImage!,
                    boundaries: ayahBoundaries,
                    selectedIndex: selectedBoundaryIndex,
                    scaleFactor: scaleFactor,
                    panOffset: panOffset,
                    startPoint: startPoint,
                    currentPoint: currentPoint,
                    isDrawing: isDrawing,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
