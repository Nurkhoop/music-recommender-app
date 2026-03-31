import 'package:flutter/material.dart';
import '../models/playlist.dart';
import '../screens/playlist_page.dart';
import '../track.dart';

class PlaylistCard extends StatelessWidget {
  final Playlist playlist;
  final Function(Track) onTrackTap;

  const PlaylistCard({
    super.key,
    required this.playlist,
    required this.onTrackTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlaylistPage(
                playlist: playlist,
                onTrackTap: onTrackTap,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12.0),
              ),
              child: AspectRatio(
                aspectRatio: 2 / 1,
                child: Image.asset(
                  playlist.imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            ListTile(
              title: Text(
                playlist.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              subtitle: Text(
                playlist.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
