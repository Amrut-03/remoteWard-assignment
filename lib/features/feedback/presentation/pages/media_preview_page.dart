import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/widgets/circle_icon_button.dart';
import '../../domain/entities/media.dart';

/// Full-screen preview of a staged attachment. Images zoom with a pinch; videos
/// play inline. The Hero tag matches the grid tile, so it opens from where it
/// was tapped.
class MediaPreviewPage extends StatelessWidget {
  const MediaPreviewPage({super.key, required this.media});

  final StagedMedia media;

  static Route<void> route(StagedMedia media) => PageRouteBuilder<void>(
    barrierColor: Colors.black,
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (_, _, _) => MediaPreviewPage(media: media),
    transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Hero(
              tag: 'media-${media.id}',
              child: media.kind == MediaKind.video
                  ? _VideoView(path: media.path)
                  : InteractiveViewer(maxScale: 5, child: Image.file(File(media.path), fit: BoxFit.contain)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CircleIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Close',
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoView extends StatefulWidget {
  const _VideoView({required this.path});
  final String path;

  @override
  State<_VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<_VideoView> {
  late final VideoPlayerController _controller = VideoPlayerController.file(File(widget.path));
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      _controller
        ..setLooping(true)
        ..play();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Center(child: CircularProgressIndicator(color: Colors.white));
    return GestureDetector(
      onTap: () => setState(() => _controller.value.isPlaying ? _controller.pause() : _controller.play()),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(aspectRatio: _controller.value.aspectRatio, child: VideoPlayer(_controller)),
          AnimatedOpacity(
            opacity: _controller.value.isPlaying ? 0 : 1,
            duration: const Duration(milliseconds: 200),
            child: const CircleAvatar(
              radius: 32,
              backgroundColor: Colors.black45,
              child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
            ),
          ),
          Positioned(left: 16, right: 16, bottom: 32, child: VideoProgressIndicator(_controller, allowScrubbing: true)),
        ],
      ),
    );
  }
}
