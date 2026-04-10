import 'package:flutter/material.dart';
import '../models/models.dart';
import '../track.dart';
import '../components/components.dart';
import '../models/player_controller.dart';
import '../api/mock_yummy_service.dart';
import 'playlist_page.dart';
import 'category_detail_page.dart';
import 'full_player_page.dart';

class ExplorePage extends StatefulWidget {
  final CartManager cartManager;
  final OrderManager orderManager;

  const ExplorePage({
    super.key,
    required this.cartManager,
    required this.orderManager,
  });

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final MockMusicService musicService = MockMusicService();
  String selectedMood = 'Happy';
  String selectedTime = 'Morning';
  String selectedActivity = 'Relax';

  void _onTrackTap(Track track) {
    musicController.play(track);
    _openFullPlayer();
  }

  void _openFullPlayer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ListenableBuilder(
        listenable: musicController,
        builder: (context, _) => FullPlayerPage(
          track: musicController.currentTrack!,
          isPlaying: musicController.isPlaying,
          progress: musicController.sliderValue,
          currentTime: musicController.timeStr,
          onTogglePlay: musicController.togglePlay,
          onNext: musicController.next,
          onPrevious: musicController.previous,
          onSliderChange: musicController.seek,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<MusicExploreData>(
      future: musicService.getExploreData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Error loading data'));
        }

        final data = snapshot.data!;
        final tracks = data.tracks.where((track) {
          return track.mood == selectedMood || 
                 track.timeOfDay == selectedTime || 
                 track.activity == selectedActivity;
        }).toList();

        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Personalized for You',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('How are you feeling right now?', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildFilters(),
            const SizedBox(height: 32),
            _buildSectionTitle('Recommended Tracks'),
            const SizedBox(height: 12),
            _buildTrackList(tracks),
            const SizedBox(height: 32),
            _buildSectionTitle('Featured Playlists'),
            const SizedBox(height: 16),
            _buildPlaylistGrid(),
            const SizedBox(height: 32),
            _buildSectionTitle('Friend Activity'),
            const SizedBox(height: 16),
            ...data.friendPosts.map((post) => PostCard(post: post)),
            const SizedBox(height: 32),
            _buildSectionTitle('Explore Genres'),
            const SizedBox(height: 12),
            _buildGenreGrid(data.categories),
            const SizedBox(height: 100),
          ],
        );
      },
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildFilterChip('Mood', ['Happy', 'Sad', 'Calm', 'Angry'], selectedMood, (v) => setState(() => selectedMood = v)),
          const SizedBox(width: 8),
          _buildFilterChip('Time', ['Morning', 'Evening', 'Night'], selectedTime, (v) => setState(() => selectedTime = v)),
          const SizedBox(width: 8),
          _buildFilterChip('Activity', ['Study', 'Gym', 'Relax'], selectedActivity, (v) => setState(() => selectedActivity = v)),
        ],
      ),
    );
  }

  Widget _buildTrackList(List<Track> tracks) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tracks.length,
        itemBuilder: (context, index) {
          final track = tracks[index];
          return GestureDetector(
            onTap: () => _onTrackTap(track),
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(track.imageUrl, height: 160, width: 160, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 8),
                  Text(track.label, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(track.artist, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaylistGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, childAspectRatio: 0.85, crossAxisSpacing: 16, mainAxisSpacing: 16,
      ),
      itemCount: Playlist.samples.length,
      itemBuilder: (context, index) => _buildPlaylistCard(Playlist.samples[index]),
    );
  }

  Widget _buildPlaylistCard(Playlist playlist) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PlaylistPage(playlist: playlist, onTrackTap: _onTrackTap))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(image: AssetImage(playlist.imageUrl), fit: BoxFit.cover),
              ),
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.5)])),
                padding: const EdgeInsets.all(12),
                alignment: Alignment.bottomRight,
                child: Text('${playlist.tracks.length} Songs', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(playlist.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(playlist.description, style: TextStyle(color: Colors.grey[600], fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildGenreGrid(List<MusicCategory> categories) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, childAspectRatio: 1.5, crossAxisSpacing: 12, mainAxisSpacing: 12,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) => _buildGenreCard(categories[index]),
    );
  }

  Widget _buildGenreCard(MusicCategory category) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CategoryDetailPage(category: category, onTrackTap: _onTrackTap))),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: DecorationImage(image: AssetImage(category.imageUrl), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.4), BlendMode.darken)),
        ),
        child: Center(child: Text(category.genre, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)));
  }

  Widget _buildFilterChip(String label, List<String> options, String selected, ValueChanged<String> onSelected) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      itemBuilder: (context) => options.map((opt) => PopupMenuItem(value: opt, child: Text(opt))).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)), Text(selected), const Icon(Icons.arrow_drop_down)]),
      ),
    );
  }
}
