import '../track.dart';

class Playlist {
  final String name;
  final String imageUrl;
  final String description;
  final List<Track> tracks;

  Playlist({
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.tracks,
  });

  static List<Playlist> samples = [
    Playlist(
      name: 'Chill Study Vibes',
      imageUrl: 'assets/chill_study_vibes1.jpeg',
      description: 'Chill • Study • Night',
      tracks: [
        Track.samples[1],
        Track.samples[5],
        Track.samples[12],
      ],
    ),
    Playlist(
      name: 'Morning Energy',
      imageUrl: 'assets/morning_energy.jpeg',
      description: 'Happy • Morning • Wake up',
      tracks: [
        Track.samples[0],
        Track.samples[7],
        Track.samples[14],
      ],
    ),
    Playlist(
      name: 'Gym Motivation',
      imageUrl: 'assets/gym_motivation.jpg',
      description: 'Energetic • Gym • Workout',
      tracks: [
        Track.samples[2],
        Track.samples[3],
        Track.samples[10],
      ],
    ),
  ];
}
