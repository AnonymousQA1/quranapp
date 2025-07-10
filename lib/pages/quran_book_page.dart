import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ayah_box.dart';
import '../helpers/audio_helper.dart';
import '../services/audio_service.dart';
import '../widgets/audio_player_bar.dart';

class QuranBookPage extends StatefulWidget {
  final int initialPage;
  const QuranBookPage({super.key, this.initialPage = 0});

  @override
  State<QuranBookPage> createState() => _QuranBookPageState();
}

class _QuranBookPageState extends State<QuranBookPage> {
  late final PageController _pageController;
  int _currentPage = 0;
  bool _isLoading = true;

  Map<String, List<dynamic>> _ayahBoxes = {};
  bool _ayahDataLoaded = false;
  final _audioPlayer = AudioPlayer();
  dynamic _selectedAyah;
  Set<String> _bookmarkedAyahs = {};
  bool _showDebugOverlay = false;
  bool _isPlaying = false;

  // API Configuration - Try pre-production first, fallback to production
  static const Map<String, Map<String, String>> _apiConfigs = {
    'preproduction': {
      'clientId': 'f415149c-f113-445f-b57b-dfb006abc932',
      'clientSecret': 'OdHIMF6t6qkyq35hJpAyNZtwqu',
      'oauthEndpoint': 'https://prelive-oauth2.quran.foundation',
      'apiEndpoint': 'https://prelive-apis.quran.foundation',
    },
    'production': {
      'clientId': 'cfc7b421-5e73-4d78-bf05-21b5a269bdee',
      'clientSecret': 'YA9wETuvYPPxw4_44BRlUlBuy4',
      'oauthEndpoint': 'https://oauth2.quran.foundation',
      'apiEndpoint': 'https://apis.quran.foundation',
    },
  };

  String _currentEnvironment = 'preproduction';
  String? accessToken;
  String? _errorMessage;

  void _goToPage(int page) {
    if (page >= 0 && page < 604) {
      _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageController = PageController(initialPage: _currentPage);
    _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _playNextAyah();
      }
    });

    _initializeData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pageController.addListener(_onPageChanged);
      setState(() => _isLoading = false);
    });
  }

  Future<void> _initializeData() async {
    try {
      await _fetchAccessToken();
      final data = await _loadAyahBoxes();
      setState(() {
        _ayahBoxes = data;
        _ayahDataLoaded = true;
        _errorMessage = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _ayahDataLoaded = false;
          _errorMessage = e.toString();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: _initializeData,
            ),
          ),
        );
      }
    }

    // Load bookmarks separately
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _bookmarkedAyahs = prefs.getStringList('bookmarkedAyahs')?.toSet() ?? {};
      });
    } catch (e) {
      print('Error loading bookmarks: $e');
    }
  }

  Future<void> _fetchAccessToken() async {
    Exception? lastException;

    // Try both environments
    for (String env in ['preproduction', 'production']) {
      try {
        final config = _apiConfigs[env]!;
        print('Trying $env environment...');

        final response = await http.post(
          Uri.parse('${config['oauthEndpoint']}/auth/realms/qf/protocol/openid-connect/token'),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'grant_type': 'client_credentials',
            'client_id': config['clientId']!,
            'client_secret': config['clientSecret']!,
          },
        ).timeout(const Duration(seconds: 15));

        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          accessToken = data['access_token'];
          _currentEnvironment = env;
          print('✅ Access token obtained successfully from $env');
          return;
        } else {
          throw Exception('HTTP ${response.statusCode}: ${response.body}');
        }
      } catch (e) {
        print('❌ Failed to authenticate with $env: $e');
        lastException = Exception('Failed with $env: $e');
        continue;
      }
    }

    throw lastException ?? Exception('Failed to fetch access token from both environments');
  }

  Future<Map<String, List<dynamic>>> _loadAyahBoxes() async {
    if (accessToken == null) {
      throw Exception('No access token available');
    }

    final config = _apiConfigs[_currentEnvironment]!;
    Map<String, List<dynamic>> result = {};

    print('Loading ayah boxes using $_currentEnvironment environment...');

    for (int page = 1; page <= 604; page++) {
      try {
        final response = await http.get(
          Uri.parse('${config['apiEndpoint']}/content/api/v4/verses/by_page/$page?words=false'),
          headers: {
            'x-auth-token': accessToken!,
            'x-client-id': config['clientId']!,
          },
        ).timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          result[page.toString().padLeft(3, '0')] = data;
        } else {
          print('Failed to load page $page: ${response.statusCode} - ${response.body}');
          throw Exception('Failed to load mapping for page $page: ${response.statusCode}');
        }
      } catch (e) {
        print('Error loading page $page: $e');
        throw Exception('Failed to load page $page: $e');
      }

      // Add a small delay to avoid overwhelming the API
      if (page % 10 == 0) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }

    print('✅ Successfully loaded ${result.length} pages');
    return result;
  }

  void _playNextAyah() async {
    if (_selectedAyah == null) return;

    String currentKey = _selectedAyah['verse_key'];
    int currentSurah = int.parse(currentKey.split(':')[0]);
    int currentAyah = int.parse(currentKey.split(':')[1]);

    dynamic nextAyah;
    for (int page = _currentPage + 1; page <= 604; page++) {
      final pageNumber = page.toString().padLeft(3, '0');
      final ayahs = _ayahBoxes[pageNumber] ?? [];

      final sorted = ayahs.where((a) {
        int surah = int.parse(a['verse_key'].split(':')[0]);
        int ayah = int.parse(a['verse_key'].split(':')[1]);
        return surah > currentSurah || (surah == currentSurah && ayah > currentAyah);
      }).toList();

      if (sorted.isNotEmpty) {
        nextAyah = sorted.first;
        _goToPage(page - 1);
        break;
      }
    }

    if (nextAyah != null) {
      _handleAyahTap(nextAyah);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🎉 You've finished all ayahs!")),
        );
      }
    }
  }

  void _onPageChanged() {
    final newPage = _pageController.page?.round() ?? 0;
    if (newPage != _currentPage) {
      setState(() {
        _currentPage = newPage;
        _selectedAyah = null;
      });
      HapticFeedback.selectionClick();
    }
  }

  void _handleAyahTap(dynamic ayah) async {
    setState(() => _selectedAyah = ayah);
    final verseKey = ayah['verse_key'];
    final surah = verseKey.split(':')[0];
    final ayahNum = verseKey.split(':')[1];
    final url = QuranAudioService.buildEveryAyahUrl(
      surah: int.parse(surah),
      ayah: int.parse(ayahNum),
    );
    if (url != null) {
      await _audioPlayer.setUrl(url);
      await _audioPlayer.play();
      setState(() => _isPlaying = true);
    }
  }

  void _switchEnvironment() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Switch Environment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current: $_currentEnvironment'),
            const SizedBox(height: 16),
            const Text('This will reload all data with different API credentials.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentEnvironment = _currentEnvironment == 'preproduction'
                    ? 'production'
                    : 'preproduction';
                _ayahDataLoaded = false;
                _isLoading = true;
                accessToken = null;
              });
              _initializeData();
            },
            child: const Text('Switch'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quran Page ${_currentPage + 1}'),
        actions: [
          IconButton(
            icon: Icon(_showDebugOverlay ? Icons.visibility_off : Icons.bug_report),
            onPressed: () => setState(() => _showDebugOverlay = !_showDebugOverlay),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'switch_env') {
                _switchEnvironment();
              } else if (value == 'retry') {
                _initializeData();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'switch_env',
                child: Text('Switch to ${_currentEnvironment == 'preproduction' ? 'production' : 'preproduction'}'),
              ),
              const PopupMenuItem(
                value: 'retry',
                child: Text('Retry Loading'),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_errorMessage != null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Failed to load Quran data'),
                  const SizedBox(height: 8),
                  Text(
                    'Environment: $_currentEnvironment',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _initializeData,
                    child: const Text('Retry'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _switchEnvironment,
                    child: const Text('Switch Environment'),
                  ),
                ],
              ),
            )
          else if (!_ayahDataLoaded)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading Quran data...'),
                ],
              ),
            )
          else
            PageView.builder(
              controller: _pageController,
              reverse: true,
              itemCount: 604,
              itemBuilder: (context, index) {
                final pageNumber = (index + 1).toString().padLeft(3, '0');
                final ayahs = _ayahBoxes[pageNumber] ?? [];
                return LayoutBuilder(
                  builder: (context, constraints) {
                    double containerWidth = constraints.maxWidth;
                    double containerHeight = constraints.maxHeight;

                    double originalImageWidth = 2600;
                    double originalImageHeight = 4206;

                    double scaleX = containerWidth / originalImageWidth;
                    double scaleY = containerHeight / originalImageHeight;

                    return Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: Image.asset(
                              'assets/quran_pages/$pageNumber.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        ...ayahs.map((a) => Positioned(
                          left: a['x'] * scaleX,
                          top: a['y'] * scaleY,
                          width: a['width'] * scaleX,
                          height: a['height'] * scaleY,
                          child: GestureDetector(
                            onTap: () => _handleAyahTap(a),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _selectedAyah?['verse_key'] == a['verse_key']
                                    ? Colors.teal.withOpacity(0.3)
                                    : _showDebugOverlay
                                    ? Colors.red.withOpacity(0.2)
                                    : null,
                                border: _showDebugOverlay
                                    ? Border.all(color: Colors.red)
                                    : null,
                              ),
                            ),
                          ),
                        )),
                      ],
                    );
                  },
                );
              },
            ),
          if (_ayahDataLoaded)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: AudioPlayerBar(
                audioPlayer: _audioPlayer,
                reciterName: 'Mishary Al Afasy',
                surahAyahLabel: _selectedAyah != null
                    ? 'Surah ${_selectedAyah!['verse_key']}'
                    : 'No Ayah selected',
                onPrevious: () {},
                onPlayPause: () async {
                  if (_isPlaying) {
                    await _audioPlayer.pause();
                  } else {
                    if (_selectedAyah != null) {
                      final verseKey = _selectedAyah!['verse_key'];
                      final surah = verseKey.split(':')[0];
                      final ayahNum = verseKey.split(':')[1];
                      final url = QuranAudioService.buildEveryAyahUrl(
                        surah: int.parse(surah),
                        ayah: int.parse(ayahNum),
                      );
                      if (url != null) {
                        await _audioPlayer.setUrl(url);
                        await _audioPlayer.play();
                      }
                    }
                  }
                  setState(() => _isPlaying = !_isPlaying);
                },
                onNext: () {},
                isPlaying: _isPlaying,
                onSettings: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (ctx) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.settings),
                          title: const Text('Settings'),
                        ),
                        ListTile(
                          leading: const Icon(Icons.swap_horiz),
                          title: Text('Current: $_currentEnvironment'),
                          subtitle: const Text('Tap to switch environment'),
                          onTap: () {
                            Navigator.pop(context);
                            _switchEnvironment();
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.refresh),
                          title: const Text('Reload Data'),
                          onTap: () {
                            Navigator.pop(context);
                            _initializeData();
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }
}