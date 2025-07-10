import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class LiveStreamPage extends StatefulWidget {
  final String type;
  const LiveStreamPage({super.key, required this.type});

  @override
  State<LiveStreamPage> createState() => _LiveStreamPageState();
}

class _LiveStreamPageState extends State<LiveStreamPage> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();

    final videoId = widget.type == 'makkah'
        ? 'KK57mVmd6f0'   // Replace with real live stream ID
        : 'rHWSRMcGGBQ';  // Replace with real live stream ID

    _controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        playsInline: true,
        enableJavaScript: true,
        mute: true
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jonli Efir')),
      body: Center(
        child: YoutubePlayer(
          controller: _controller,
          aspectRatio: 16 / 9,
        ),
      ),
    );
  }
}
