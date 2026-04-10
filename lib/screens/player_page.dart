import 'package:flutter/material.dart';
import '../track.dart';
import 'full_player_page.dart';
import '../models/player_controller.dart';

class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  String _searchQuery = '';
  String _sortOption = 'Title';

  @override
  void initState() {
    super.initState();
    musicController.addListener(_update);
  }

  @override
  void dispose() {
    musicController.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (mounted) setState(() {});
  }

  void _openFullPlayer() {
    if (musicController.currentTrack == null) return;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ListenableBuilder(
        listenable: musicController,
        builder: (context, _) {
          return FullPlayerPage(
            track: musicController.currentTrack!,
            isPlaying: musicController.isPlaying,
            progress: musicController.sliderValue,
            currentTime: musicController.timeStr,
            onTogglePlay: musicController.togglePlay,
            onNext: musicController.next,
            onPrevious: musicController.previous,
            onSliderChange: musicController.seek,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Track> tracks = Track.samples.where((t) => 
      t.label.toLowerCase().contains(_searchQuery.toLowerCase()) || 
      t.artist.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();

    if (_sortOption == 'Artist') {
      tracks.sort((a, b) => a.artist.compareTo(b.artist));
    } else if (_sortOption == 'Duration') {
      tracks.sort((a, b) => a.duration.compareTo(b.duration));
    } else if (_sortOption == 'Title') {
      tracks.sort((a, b) => a.label.compareTo(b.label));
    }

    return Stack(
      children: [
        Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 100),
                itemCount: tracks.length,
                itemBuilder: (context, i) {
                  final t = tracks[i];
                  final isCurrent = musicController.currentTrack?.label == t.label;
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(t.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
                    ),
                    title: Text(
                      t.label, 
                      style: TextStyle(
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        color: isCurrent ? Theme.of(context).colorScheme.primary : null,
                      )
                    ),
                    subtitle: Text(t.artist),
                    trailing: isCurrent && musicController.isPlaying 
                        ? Icon(Icons.graphic_eq, color: Theme.of(context).colorScheme.primary) 
                        : Text(t.duration),
                    onTap: () {
                      musicController.play(t);
                      _openFullPlayer();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search songs or artists...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15), 
                  borderSide: BorderSide.none
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (v) => setState(() => _sortOption = v),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Title', child: Text('Sort by Title')),
              const PopupMenuItem(value: 'Artist', child: Text('Sort by Artist')),
              const PopupMenuItem(value: 'Duration', child: Text('Sort by Duration')),
            ],
          ),
        ],
      ),
    );
  }
}
