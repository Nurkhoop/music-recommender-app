import '../track.dart';

class MusicCategory {
  final String genre;
  final String numberOfTracks;
  final String imageUrl;
  final List<Track> tracks;

  MusicCategory({
    required this.genre,
    required this.numberOfTracks,
    required this.imageUrl,
    required this.tracks,
  });

  static List<MusicCategory> samples = [
    MusicCategory(
      genre: 'Chill',
      numberOfTracks: '6 Tracks',
      imageUrl: 'assets/chill_music.jpg',
      tracks: [
        Track.samples[1],
        Track.samples[4],
        Track.samples[9],
        Track.samples[16],
        Track.samples[22],
        Track.samples[23],
      ],
    ),
    MusicCategory(
      genre: 'Pop',
      numberOfTracks: '6 Tracks',
      imageUrl: 'assets/pop_music.jpeg',
      tracks: [
        Track.samples[0],
        Track.samples[2],
        Track.samples[3],
        Track.samples[7],
        Track.samples[10],
        Track.samples[11],
      ],
    ),
    MusicCategory(
      genre: 'Lofi',
      numberOfTracks: '6 Tracks',
      imageUrl: 'assets/lofi_music.jpg',
      tracks: [
        Track.samples[5],
        Track.samples[12],
        Track.samples[14],
        Track.samples[20],
        Track.samples[26],
        Track.samples[29],
      ],
    ),
  ];
}
