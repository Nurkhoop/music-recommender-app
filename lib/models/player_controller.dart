import 'dart:async';
import 'package:flutter/material.dart';
import '../track.dart';

class PlayerController extends ChangeNotifier {
  Track? currentTrack;
  bool isPlaying = false;
  double sliderValue = 0.0;
  int currentSeconds = 0;
  Timer? timer;

  void play(Track track) {
    if (currentTrack?.label == track.label) {
      if (!isPlaying) togglePlay();
      return;
    }
    
    currentTrack = track;
    isPlaying = true;
    sliderValue = 0.0;
    currentSeconds = 0;
    startTimer();
    notifyListeners();
  }

  void togglePlay() {
    if (currentTrack == null) return;
    isPlaying = !isPlaying;
    if (isPlaying) {
      startTimer();
    } else {
      timer?.cancel();
    }
    notifyListeners();
  }

  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (isPlaying && currentTrack != null) {
        currentSeconds++;
        final total = _durationToSeconds(currentTrack!.duration);
        sliderValue = (currentSeconds / total).clamp(0.0, 1.0);
        
        if (sliderValue >= 1.0) {
          next();
        }
        notifyListeners();
      }
    });
  }

  void next() {
    if (currentTrack == null) return;
    int index = Track.samples.indexOf(currentTrack!);
    int nextIndex = (index + 1) % Track.samples.length;
    play(Track.samples[nextIndex]);
  }

  void previous() {
    if (currentTrack == null) return;
    int index = Track.samples.indexOf(currentTrack!);
    int prevIndex = (index - 1 + Track.samples.length) % Track.samples.length;
    play(Track.samples[prevIndex]);
  }

  void seek(double value) {
    if (currentTrack == null) return;
    sliderValue = value;
    currentSeconds = (value * _durationToSeconds(currentTrack!.duration)).toInt();
    notifyListeners();
  }

  int _durationToSeconds(String d) {
    final p = d.split(':');
    if (p.length < 2) return 0;
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }
  
  String get timeStr {
    final minutes = currentSeconds ~/ 60;
    final seconds = currentSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

final musicController = PlayerController();
