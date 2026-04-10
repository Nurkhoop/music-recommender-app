import 'package:flutter/material.dart';
import '../models/playlist.dart';
import '../track.dart';
import '../models/player_controller.dart';

class PlaylistPage extends StatelessWidget {
  final Playlist playlist;
  final Function(Track) onTrackTap;

  const PlaylistPage({
    super.key,
    required this.playlist,
    required this.onTrackTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            stretch: true,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'playlist_art_${playlist.name}',
                    child: Image.asset(
                      playlist.imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          playlist.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          playlist.description,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  const Icon(Icons.favorite_border, color: Colors.grey),
                  const SizedBox(width: 20),
                  const Icon(Icons.download_for_offline_outlined, color: Colors.grey),
                  const SizedBox(width: 20),
                  const Icon(Icons.more_vert, color: Colors.grey),
                  const Spacer(),
                  IconButton(
                    onPressed: () => onTrackTap(playlist.tracks.first),
                    icon: const Icon(Icons.shuffle, color: Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      if (playlist.tracks.isNotEmpty) {
                        onTrackTap(playlist.tracks.first);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded, size: 32, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final track = playlist.tracks[index];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.asset(track.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
                    ),
                    title: Text(
                      track.label,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(track.artist, style: const TextStyle(fontSize: 13)),
                    trailing: const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                    onTap: () => onTrackTap(track),
                  );
                },
                childCount: playlist.tracks.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}
