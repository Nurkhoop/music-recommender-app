import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'constants.dart';
import 'components/components.dart';
import 'models/models.dart';
import 'screens/screens.dart';
import 'models/player_controller.dart';

class Home extends StatefulWidget {
  const Home({
    super.key,
    required this.auth,
    required this.cartManager,
    required this.ordersManager,
    required this.changeTheme,
    required this.changeColor,
    required this.colorSelected,
    required this.tab,
  });

  final YummyAuth auth;
  final int tab;
  final CartManager cartManager;
  final OrderManager ordersManager;
  final ColorSelection colorSelected;
  final void Function(bool useLightMode) changeTheme;
  final void Function(int value) changeColor;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<NavigationDestination> appBarDestinations = const [
    NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Discover', selectedIcon: Icon(Icons.explore)),
    NavigationDestination(icon: Icon(Icons.play_circle_outline), label: 'Player', selectedIcon: Icon(Icons.play_circle_filled)),
    NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'Vinyl Shop', selectedIcon: Icon(Icons.shopping_cart)),
    NavigationDestination(icon: Icon(Icons.local_shipping_outlined), label: 'Orders', selectedIcon: Icon(Icons.local_shipping)),
    NavigationDestination(icon: Icon(Icons.person_outline), label: 'Account', selectedIcon: Icon(Icons.person))
  ];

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
    final pages = [
      ExplorePage(cartManager: widget.cartManager, orderManager: widget.ordersManager),
      const PlayerPage(),
      VinylShopPage(cartManager: widget.cartManager),
      MyOrdersPage(orderManager: widget.ordersManager),
      AccountPage(
        onLogOut: (logout) async { widget.auth.signOut().then((value) => context.go('/login')); },
        changeTheme: widget.changeTheme,
        changeColor: widget.changeColor,
        colorSelected: widget.colorSelected,
        user: User(firstName: 'Nurkhan', lastName: 'M', role: 'Music Lover', profileImageUrl: 'assets/profile_pics/person_stef.jpeg', points: 500, darkMode: true),
      )
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle(widget.tab), style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          _buildCartButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: musicController,
        builder: (context, _) {
          return Stack(
            children: [
              IndexedStack(index: widget.tab, children: pages),
              if (musicController.currentTrack != null && widget.tab != 2 && widget.tab != 4)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildGlobalMiniPlayer(),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.tab,
        onDestinationSelected: (index) => context.go('/$index'),
        destinations: appBarDestinations,
      ),
    );
  }

  Widget _buildCartButton() {
    return ListenableBuilder(
      listenable: widget.cartManager,
      builder: (context, _) {
        return Stack(
          children: [
            IconButton(icon: const Icon(Icons.shopping_basket), onPressed: () => context.push('/checkout')),
            if (!widget.cartManager.isEmpty)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                  constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                  child: Text('${widget.cartManager.items.length}', style: const TextStyle(color: Colors.white, fontSize: 8), textAlign: TextAlign.center),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildGlobalMiniPlayer() {
    final track = musicController.currentTrack!;
    return GestureDetector(
      onTap: _openFullPlayer,
      child: Container(
        height: 65,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(track.imageUrl, width: 45, height: 45, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(track.label, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(track.artist, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            IconButton(
              icon: Icon(musicController.isPlaying ? Icons.pause : Icons.play_arrow), 
              onPressed: musicController.togglePlay
            ),
            IconButton(
              icon: const Icon(Icons.close), 
              onPressed: () => setState(() => musicController.currentTrack = null)
            ),
          ],
        ),
      ),
    );
  }

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0: return 'Discover';
      case 1: return 'Player';
      case 2: return 'Vinyl Shop';
      case 3: return 'Orders';
      case 4: return 'Profile';
      default: return 'Music App';
    }
  }
}
