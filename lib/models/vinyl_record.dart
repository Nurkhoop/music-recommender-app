import 'package:uuid/uuid.dart';

class Item {
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  Item({
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });
}

class VinylRecord {
  final String id;
  final String title;
  final String artist;
  final double price;
  final String imageUrl;
  final String description;

  VinylRecord({
    required this.id,
    required this.title,
    required this.artist,
    required this.price,
    required this.imageUrl,
    required this.description,
  });

  static List<VinylRecord> samples = [
    VinylRecord(
      id: const Uuid().v4(),
      title: '7 rings',
      artist: 'Ariana Grande',
      price: 24.99,
      imageUrl: 'assets/7rings.jpg',
      description: 'The hit single vinyl from Ariana Grande.',
    ),
    VinylRecord(
      id: const Uuid().v4(),
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      price: 19.99,
      imageUrl: 'assets/blindinglights.jpeg',
      description: 'Synth-pop perfection on wax.',
    ),
    VinylRecord(
      id: const Uuid().v4(),
      title: 'After Hours',
      artist: 'The Weeknd',
      price: 34.99,
      imageUrl: 'assets/starboy.jpeg',
      description: 'A masterpiece of modern pop.',
    ),
    VinylRecord(
      id: const Uuid().v4(),
      title: 'Positions',
      artist: 'Ariana Grande',
      price: 29.99,
      imageUrl: 'assets/positions.jpg',
      description: 'Lush R&B textures on high-quality vinyl.',
    ),
  ];
}
