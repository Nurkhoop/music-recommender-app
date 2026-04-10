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
      description: 'Lofi • Calm • Focus',
      tracks: [
        Track.samples[12], // Dollhouse
        Track.samples[14], // thank u, next
        Track.samples[20], // midnight love
        Track.samples[26], // Mad Hatter
        Track.samples[29], // The Hills
        Track.samples[5],  // we fell in love in october
      ],
    ),
    Playlist(
      name: 'Morning Energy',
      imageUrl: 'assets/morning_energy.jpeg',
      description: 'Pop • Happy • Sunny',
      tracks: [
        Track.samples[0],  // 7 rings
        Track.samples[7],  // Positions
        Track.samples[14], // thank u, next
        Track.samples[18], // Rain On Me
        Track.samples[21], // No Tears Left to Cry
        Track.samples[28], // Into You
      ],
    ),
    Playlist(
      name: 'Gym Motivation',
      imageUrl: 'assets/gym_motivation.jpg',
      description: 'Energetic • Gym • Power',
      tracks: [
        Track.samples[2],  // Bad Romance
        Track.samples[3],  // Blinding Lights
        Track.samples[10], // Single Ladies
        Track.samples[11], // Poker Face
        Track.samples[15], // Starboy
        Track.samples[17], // Formation
        Track.samples[24], // Cuff It
        Track.samples[27], // bad idea!
      ],
    ),
    Playlist(
      name: 'Deep Melancholy',
      imageUrl: 'assets/videogames.jpg',
      description: 'Sad • Calm • Night',
      tracks: [
        Track.samples[4],  // Summertime Sadness
        Track.samples[9],  // Video Games
        Track.samples[16], // Born to Die
        Track.samples[19], // Pity Party
        Track.samples[23], // West Coast
      ],
    ),
  ];
}
