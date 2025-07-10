import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran_app/pages/quran_book_page.dart';
import 'dart:convert';
import '../models/page_meta.dart';

class QuranMenuPage extends StatefulWidget {
  const QuranMenuPage({super.key});

  @override
  State<QuranMenuPage> createState() => _QuranMenuPageState();
}

class _QuranMenuPageState extends State<QuranMenuPage> {
  List<PageMeta> _metaList = [];
  List<PageMeta> _uniqueSurahs = [];
  List<PageMeta> _filteredSurahs = [];
  List<PageMeta> _juzList = [];
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _showingSurahs = true;
  final List<String> _hints = [
    'Izlashni boshlang',
    'Yaseen',
    'Al-Fatiha',
    'Rahmat',
    'An-Nas',
    'Nur',
    'Hud',
    'Imon',
    'Qiyomat',
  ];
  int _hintIndex = 0;
  String _animatedHint = "";
  int _charIndex = 0;
  bool _animateHints = true;

  @override
  void initState() {
    super.initState();
    _loadMeta();
    _searchFocusNode.addListener(() {
      setState(() {
        _animateHints = !_searchFocusNode.hasFocus;
        if (!_animateHints) _animatedHint = '';
      });
    });
    _startHintCycle();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _startHintCycle() async {
    while (mounted) {
      if (!_animateHints) {
        await Future.delayed(const Duration(milliseconds: 500));
        continue;
      }

      final hint = _hints[_hintIndex];
      _animatedHint = "";
      _charIndex = 0;

      while (_charIndex <= hint.length && mounted && _animateHints) {
        setState(() {
          _animatedHint = hint.substring(0, _charIndex);
        });
        _charIndex++;
        await Future.delayed(const Duration(milliseconds: 100));
      }

      await Future.delayed(const Duration(milliseconds: 1500));

      _charIndex = hint.length;
      while (_charIndex >= 0 && mounted && _animateHints) {
        setState(() {
          _animatedHint = hint.substring(0, _charIndex);
        });
        _charIndex--;
        await Future.delayed(const Duration(milliseconds: 110));
      }

      setState(() {
        _hintIndex = (_hintIndex + 1) % _hints.length;
      });

      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  Future<void> _loadMeta() async {
    final jsonStr =
    await rootBundle.loadString('assets/data/full_quran_meta.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    final meta = jsonList.map((e) => PageMeta.fromJson(e)).toList();

    final Map<String, PageMeta> uniqueSurahs = {};
    for (var e in meta) {
      if (!uniqueSurahs.containsKey(e.surah)) {
        uniqueSurahs[e.surah] = e;
      }
    }

    final List<PageMeta> juzList = [];
    for (int i = 1; i <= 30; i++) {
      final juzMeta = meta.firstWhere((e) => e.juz == i);
      juzList.add(juzMeta);
    }

    setState(() {
      _metaList = meta;
      _uniqueSurahs = uniqueSurahs.values.toList();
      _filteredSurahs = _uniqueSurahs;
      _juzList = juzList;
    });
  }

  void _search(String query) {
    final q = query.toLowerCase();
    final results =
    _uniqueSurahs.where((e) => e.surah.toLowerCase().contains(q)).toList();

    setState(() => _filteredSurahs = results);
  }

  void _goToPage(int pageNumber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuranBookPage(initialPage: pageNumber),
      ),
    );
  }

  Widget _buildSurahContent() {
    return _filteredSurahs.isEmpty
        ? const Center(child: Text("Hech narsa topilmadi"))
        : ListView.builder(
      itemCount: _filteredSurahs.length,
      itemBuilder: (context, index) {
        final surah = _filteredSurahs[index];
        return ListTile(
          title: Text(surah.surah),
          trailing: Text("Sahifa ${surah.page}"),
          onTap: () => _goToPage(surah.page - 1),
        );
      },
    );
  }

  Widget _buildJuzContent() {
    return ListView.builder(
      itemCount: _juzList.length,
      itemBuilder: (context, index) {
        final juz = _juzList[index];
        return ListTile(
          title: Text("Juz ${juz.juz}"),
          subtitle: Text(juz.surah),
          trailing: Text("Sahifa ${juz.page}"),
          onTap: () => _goToPage(juz.page - 1),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Qur'on bo'limi"),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              onPressed: () => _goToPage(0),
              icon: const Icon(Icons.menu_book),
              label: const Text("Read as Book"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              focusNode: _searchFocusNode,
              controller: _searchController,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: _animatedHint,
                prefixIcon: const Icon(Icons.search),
                border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _showingSurahs = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                            _showingSurahs ? Colors.teal : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            "Sura",
                            style: TextStyle(
                              color: _showingSurahs
                                  ? Colors.white
                                  : Colors.grey.shade700,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _showingSurahs = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                            !_showingSurahs ? Colors.teal : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            "Juz",
                            style: TextStyle(
                              color: !_showingSurahs
                                  ? Colors.white
                                  : Colors.grey.shade700,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _showingSurahs ? _buildSurahContent() : _buildJuzContent(),
          ),
        ],
      ),
    );
  }
}
