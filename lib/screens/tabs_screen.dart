import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import 'categories_screen.dart';
import 'favourite_screen.dart';

class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key});

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  int _index = 0;

  void _selectTab(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final favoriteCount = AppScope.of(context).favoriteCount;

    Widget favIcon(IconData icon) => Badge(
          isLabelVisible: favoriteCount > 0,
          label: Text('$favoriteCount'),
          child: Icon(icon),
        );

    return Scaffold(
      // IndexedStack keeps each tab's scroll position and search text.
      body: IndexedStack(
        index: _index,
        children: [
          const CategoriesScreen(),
          FavouritesScreen(onExplore: () => _selectTab(0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: favIcon(Icons.favorite_border_rounded),
            selectedIcon: favIcon(Icons.favorite_rounded),
            label: 'Favourites',
          ),
        ],
      ),
    );
  }
}
