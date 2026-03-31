import 'dart:async';
import 'package:flutter/material.dart';
import 'track.dart';

class TrackDetail extends StatefulWidget {
  final Track track;

  const TrackDetail({
    super.key,
    required this.track,
  });

  @override
  State<TrackDetail> createState() => _TrackDetailState();
}

class _TrackDetailState extends State<TrackDetail> {
  double _sliderVal = 0.0;
  bool _isPlaying = false;
  Timer? _timer;
  late Track _currentTrack;

  @override
  void initState() {
    super.initState();
    _currentTrack = widget.track;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int _getDurationInSeconds(String duration) {
    final parts = duration.split(':');
    if (parts.length != 2) return 0;
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_isPlaying) {
      final totalSeconds = _getDurationInSeconds(_currentTrack.duration);
      if (totalSeconds == 0) return;

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _sliderVal += 1 / totalSeconds;
          if (_sliderVal >= 1.0) {
            _sliderVal = 1.0;
            _isPlaying = false;
            _timer?.cancel();
          }
        });
      });
    } else {
      _timer?.cancel();
    }
  }

  void _nextTrack() {
    int currentIndex = Track.samples.indexOf(_currentTrack);
    setState(() {
      _currentTrack = Track.samples[(currentIndex + 1) % Track.samples.length];
      _sliderVal = 0.0;
      if (_isPlaying) {
        _timer?.cancel();
        _isPlaying = false;
        _togglePlay();
      }
    });
  }

  void _previousTrack() {
    int currentIndex = Track.samples.indexOf(_currentTrack);
    setState(() {
      _currentTrack = Track.samples[(currentIndex - 1 + Track.samples.length) % Track.samples.length];
      _sliderVal = 0.0;
      if (_isPlaying) {
        _timer?.cancel();
        _isPlaying = false;
        _togglePlay();
      }
    });
  }

  String _formatTime(double sliderValue) {
    final totalSeconds = _getDurationInSeconds(_currentTrack.duration);
    final currentSeconds = (sliderValue * totalSeconds).toInt();
    final minutes = currentSeconds ~/ 60;
    final seconds = currentSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentTrack.label),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: Column(
        children: <Widget>[
          // Hero Image Section
          Stack(
            children: [
              Hero(
                tag: 'track_art_${_currentTrack.label}',
                child: Container(
                  height: 400,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(_currentTrack.imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Container(
                height: 400,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.3),
                      Colors.transparent,
                      Theme.of(context).scaffoldBackgroundColor,
                    ],
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _currentTrack.label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentTrack.artist,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 40),

                  // Playback Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.skip_previous_rounded, size: 48),
                        onPressed: _previousTrack,
                      ),
                      GestureDetector(
                        onTap: _togglePlay,
                        child: CircleAvatar(
                          radius: 35,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Icon(
                            _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            size: 48,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next_rounded, size: 48),
                        onPressed: _nextTrack,
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Progress Slider
                  Column(
                    children: [
                      Slider(
                        min: 0.0,
                        max: 1.0,
                        value: _sliderVal,
                        activeColor: Theme.of(context).colorScheme.primary,
                        inactiveColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                        onChanged: (newValue) {
                          setState(() {
                            _sliderVal = newValue;
                          });
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_formatTime(_sliderVal), style: const TextStyle(fontSize: 12)),
                            Text(_currentTrack.duration, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Vibe Tags
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildMiniChip(context, _currentTrack.mood),
                      const SizedBox(width: 8),
                      _buildMiniChip(context, _currentTrack.activity),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniChip(BuildContext context, String label) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
