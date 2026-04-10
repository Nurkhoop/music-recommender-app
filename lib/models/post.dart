class Post {
  String id;
  String profileImageUrl;
  String comment;
  String timestamp;
  String songTitle;

  Post({
    required this.id,
    required this.profileImageUrl,
    required this.comment,
    required this.timestamp,
    required this.songTitle,
  });
}

List<Post> posts = [
  Post(
    id: '1',
    profileImageUrl: 'assets/profile_pics/person_cesare.jpeg',
    comment: 'Starting my day with some 7 rings energy! 💍',
    timestamp: '10 min ago',
    songTitle: '7 rings - Ariana Grande',
  ),
  Post(
    id: '2',
    profileImageUrl: 'assets/profile_pics/person_stef.jpeg',
    comment: 'This lofi track is perfect for coding 💻',
    timestamp: '1 hour ago',
    songTitle: 'we fell in love in october - girl in red',
  ),
  Post(
    id: '3',
    profileImageUrl: 'assets/profile_pics/person_crispy.png',
    comment: 'Can\'t stop listening to this masterpiece.',
    timestamp: '2 hours ago',
    songTitle: 'Blinding Lights - The Weeknd',
  ),
  Post(
    id: '4',
    profileImageUrl: 'assets/profile_pics/person_joe.jpeg',
    comment: 'Workout session was fire with this on repeat! 🔥',
    timestamp: '3 hours ago',
    songTitle: 'Starboy - The Weeknd',
  ),
];
