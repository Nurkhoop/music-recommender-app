import '../models/models.dart';
import '../track.dart';

// MusicExploreData holds lists of tracks, music categories, and friend posts.
class MusicExploreData {
  final List<Track> tracks;
  final List<MusicCategory> categories;
  final List<Post> friendPosts;

  MusicExploreData(this.tracks, this.categories, this.friendPosts);
}

// Mock Music service that grabs sample data to mock up a music app request/response
class MockMusicService {
  // Batch request that gets tracks, categories, and friend's feed
  Future<MusicExploreData> getExploreData() async {
    final tracks = await _getTracks();
    final categories = await _getMusicCategories();
    final friendPosts = await _getFriendFeed();

    return MusicExploreData(tracks, categories, friendPosts);
  }

  // Get sample music categories
  Future<List<MusicCategory>> _getMusicCategories() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return MusicCategory.samples;
  }

  // Get the friend posts (sharing music)
  Future<List<Post>> _getFriendFeed() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return posts;
  }

  // Get sample tracks
  Future<List<Track>> _getTracks() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return Track.samples;
  }
}
