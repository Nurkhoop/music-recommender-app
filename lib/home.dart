import 'dart:ui';
import 'package:flutter/material.dart';
import 'components/category_card.dart';
import 'components/playlist_card.dart';
import 'models/music_category.dart';
import 'models/playlist.dart';
import 'track.dart';
import 'track_detail.dart';

class Home extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;

  const Home({
    super.key,
    required this.toggleTheme,
    required this.isDarkMode,
  });

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _selectedIndex = 0;
  Track? _currentTrack;
  bool _isPlaying = false;
  final List<Track> _recentlyPlayed = [];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onTrackTap(Track track) {
    setState(() {
      _currentTrack = track;
      _isPlaying = true;
      if (!_recentlyPlayed.contains(track)) {
        _recentlyPlayed.insert(0, track);
        if (_recentlyPlayed.length > 5) {
          _recentlyPlayed.removeLast();
        }
      } else {
        _recentlyPlayed.remove(track);
        _recentlyPlayed.insert(0, track);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      DiscoverPage(onTrackTap: _onTrackTap, recentlyPlayed: _recentlyPlayed),
      TrackList(onFavoriteChanged: () => setState(() {}), onTrackTap: _onTrackTap),
      FavoritesList(onFavoriteChanged: () => setState(() {}), onTrackTap: _onTrackTap),
      ProfileScreen(toggleTheme: widget.toggleTheme, isDarkMode: widget.isDarkMode),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _HomeState._titles[_selectedIndex],
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: _pages,
            ),
          ),
          if (_currentTrack != null) _buildMiniPlayer(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.music_note_outlined),
            activeIcon: Icon(Icons.music_note),
            label: 'Tracks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  static const List<String> _titles = [
    'Discover Music',
    'Tracks',
    'Favorites',
    'Profile',
  ];

  Widget _buildMiniPlayer() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.7),
            border: Border(top: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.2))),
          ),
          child: Row(
            children: [
              Hero(
                tag: 'mini_player_art',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset(_currentTrack!.imageUrl, width: 40, height: 40, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_currentTrack!.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(_currentTrack!.artist, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () => setState(() => _isPlaying = !_isPlaying),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _currentTrack = null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DiscoverPage extends StatefulWidget {
  final Function(Track) onTrackTap;
  final List<Track> recentlyPlayed;
  const DiscoverPage({super.key, required this.onTrackTap, required this.recentlyPlayed});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  String selectedMood = 'Happy';
  String selectedTime = 'Morning';
  String selectedActivity = 'Relax';

  List<Track> get recommendedTracks {
    return Track.samples.where((track) {
      if (selectedMood == 'Happy') return track.mood == 'Happy';
      if (selectedMood == 'Calm' && selectedActivity == 'Study') return track.activity == 'Study';
      return track.mood == selectedMood || track.activity == selectedActivity;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        if (widget.recentlyPlayed.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Recently Played',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: widget.recentlyPlayed.length,
              itemBuilder: (context, index) {
                final track = widget.recentlyPlayed[index];
                return GestureDetector(
                  onTap: () => widget.onTrackTap(track),
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 12),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(track.imageUrl, height: 60, width: 60, fit: BoxFit.cover),
                        ),
                        const SizedBox(height: 4),
                        Text(track.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 32),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personalized Recommendations',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildChoiceSection('Mood ☀️', ['Happy', 'Sad', 'Calm', 'Angry'], selectedMood, (v) => setState(() => selectedMood = v)),
              const SizedBox(height: 12),
              _buildChoiceSection('Time ⏰', ['Morning', 'Evening', 'Night'], selectedTime, (v) => setState(() => selectedTime = v)),
              const SizedBox(height: 12),
              _buildChoiceSection('Activity 👟', ['Study', 'Gym', 'Relax'], selectedActivity, (v) => setState(() => selectedActivity = v)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 180,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: recommendedTracks.length,
            itemBuilder: (context, index) {
              final track = recommendedTracks[index];
              return GestureDetector(
                onTap: () => widget.onTrackTap(track),
                child: Container(
                  width: 140,
                  margin: const EdgeInsets.only(right: 12),
                  child: Column(
                    children: [
                      Hero(
                        tag: 'track_art_${track.label}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(track.imageUrl, height: 120, width: 120, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(track.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(height: 40),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Genres',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 280,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            scrollDirection: Axis.horizontal,
            itemCount: MusicCategory.samples.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: CategoryCard(
                  category: MusicCategory.samples[index],
                  onTrackTap: widget.onTrackTap,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Featured Playlists',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: Playlist.samples.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: PlaylistCard(
                playlist: Playlist.samples[index],
                onTrackTap: widget.onTrackTap,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildChoiceSection(String label, List<String> options, String current, ValueChanged<String> onSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: options.map((option) {
            final isSelected = current == option;
            return ChoiceChip(
              label: Text(option),
              selected: isSelected,
              onSelected: (_) => onSelected(option),
              selectedColor: Theme.of(context).colorScheme.primaryContainer,
              labelStyle: TextStyle(
                color: isSelected ? Theme.of(context).colorScheme.primary : null,
                fontWeight: isSelected ? FontWeight.bold : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class TrackList extends StatefulWidget {
  final VoidCallback onFavoriteChanged;
  final Function(Track) onTrackTap;
  const TrackList({super.key, required this.onFavoriteChanged, required this.onTrackTap});

  @override
  State<TrackList> createState() => _TrackListState();
}

class _TrackListState extends State<TrackList> {
  String _searchQuery = '';
  String _sortOption = 'Name'; // New sorting option

  @override
  Widget build(BuildContext context) {
    List<Track> filteredTracks = Track.samples.where((t) => t.label.toLowerCase().contains(_searchQuery.toLowerCase()) || t.artist.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    // SORTING LOGIC
    if (_sortOption == 'Artist') {
      filteredTracks.sort((a, b) => a.artist.compareTo(b.artist));
    } else if (_sortOption == 'Duration') {
      filteredTracks.sort((a, b) => a.duration.compareTo(b.duration));
    } else {
      filteredTracks.sort((a, b) => a.label.compareTo(b.label));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                onSelected: (value) => setState(() => _sortOption = value),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'Name', child: Text('Sort by Name')),
                  const PopupMenuItem(value: 'Artist', child: Text('Sort by Artist')),
                  const PopupMenuItem(value: 'Duration', child: Text('Sort by Duration')),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 1,
              childAspectRatio: MediaQuery.of(context).size.width > 600 ? 0.8 : 1.3,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
            ),
            itemCount: filteredTracks.length,
            itemBuilder: (BuildContext context, int index) {
              final track = filteredTracks[index];
              bool isFav = track.isFavorite == true;

              return GestureDetector(
                onTap: () {
                  widget.onTrackTap(track);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TrackDetail(track: track),
                    ),
                  ).then((_) => setState(() {}));
                },
                child: Stack(
                  children: [
                    Card(
                      elevation: 2.0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: Hero(
                              tag: 'track_art_${track.label}',
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                child: Image.asset(track.imageUrl, fit: BoxFit.cover),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(track.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                                Text(track.artist, style: TextStyle(color: Colors.grey[600])),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
                        child: IconButton(
                          iconSize: 20,
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                          icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.grey[700]),
                          onPressed: () {
                            setState(() => track.isFavorite = !isFav);
                            widget.onFavoriteChanged();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class FavoritesList extends StatefulWidget {
  final VoidCallback onFavoriteChanged;
  final Function(Track) onTrackTap;
  const FavoritesList({super.key, required this.onFavoriteChanged, required this.onTrackTap});

  @override
  State<FavoritesList> createState() => _FavoritesListState();
}

class _FavoritesListState extends State<FavoritesList> {
  @override
  Widget build(BuildContext context) {
    final favorites = Track.samples.where((track) => track.isFavorite == true).toList();

    if (favorites.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text('No favorites yet', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final track = favorites[index];
        return Dismissible(
          key: Key(track.label),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.red,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) {
            setState(() => track.isFavorite = false);
            widget.onFavoriteChanged();
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(8),
              leading: Hero(
                tag: 'track_art_${track.label}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(track.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
                ),
              ),
              title: Text(track.label, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${track.artist} • ${track.duration}'),
              trailing: IconButton(
                icon: const Icon(Icons.favorite, color: Colors.red),
                onPressed: () {
                  setState(() => track.isFavorite = false);
                  widget.onFavoriteChanged();
                },
              ),
              onTap: () {
                widget.onTrackTap(track);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TrackDetail(track: track)),
                ).then((_) => setState(() {}));
              },
            ),
          ),
        );
      },
    );
  }
}

class ProfileScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;
  const ProfileScreen({super.key, required this.toggleTheme, required this.isDarkMode});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  final _nameController = TextEditingController(text: 'Nurkhan');
  final _emailController = TextEditingController(text: 'nurkhan@example.com');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int likedCount = Track.samples.where((t) => t.isFavorite).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 60,
            backgroundColor: Colors.deepOrangeAccent,
            child: Icon(Icons.person, size: 60, color: Colors.white),
          ),
          const SizedBox(height: 24),
          if (_isEditing) ...[
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nickname', border: OutlineInputBorder(), prefixIcon: Icon(Icons.face))),
            const SizedBox(height: 16),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
          ] else ...[
            Text(_nameController.text, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_emailController.text, style: TextStyle(color: Colors.grey[600])),
          ],
          
          const SizedBox(height: 32),
          
          // STATS SECTION
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your Listening Stats', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 20),
                _buildStatRow(Icons.favorite, 'Tracks Liked', '$likedCount'),
                const Divider(height: 30),
                _buildStatRow(Icons.music_note, 'Top Genre', 'Chill'),
                const Divider(height: 30),
                _buildStatRow(Icons.timer, 'Listen Time', '4.5h'),
              ],
            ),
          ),

          const SizedBox(height: 32),
          const Divider(),
          ListTile(
            leading: Icon(widget.isDarkMode ? Icons.dark_mode : Icons.light_mode),
            title: const Text('Appearance'),
            trailing: Switch(value: widget.isDarkMode, onChanged: (value) => widget.toggleTheme()),
          ),
          const Divider(),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              icon: Icon(_isEditing ? Icons.save : Icons.edit),
              onPressed: () => setState(() => _isEditing = !_isEditing),
              label: Text(_isEditing ? 'Save Changes' : 'Edit Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontSize: 14)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
