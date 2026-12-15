import 'package:material_ui/material_ui.dart';

import '../models/dummy_data.dart';
import '../models/meal.dart';
import '../state/app_state.dart';
import '../widgets/category_item.dart';
import '../widgets/meal_card.dart';
import 'filter_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  List<Meal> _searchResults(AppState state) {
    final q = _query.trim().toLowerCase();
    return state.meals
        .where((m) =>
            m.title.toLowerCase().contains(q) ||
            m.ingredients.any((i) => i.toLowerCase().contains(q)))
        .toList();
  }

  List<Meal> _quickMeals(AppState state) =>
      state.meals.where((m) => m.duration <= 30).toList()
        ..sort((a, b) => a.duration.compareTo(b.duration));

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = AppScope.of(context);
    final searching = _query.trim().isNotEmpty;
    final activeFilters = state.filters;

    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'What are we cooking today?',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SearchBar(
                              controller: _searchController,
                              hintText: 'Search recipes or ingredients',
                              elevation: const WidgetStatePropertyAll(0),
                              backgroundColor: WidgetStatePropertyAll(
                                theme.colorScheme.surfaceContainerHigh,
                              ),
                              padding: const WidgetStatePropertyAll(
                                EdgeInsets.symmetric(horizontal: 16),
                              ),
                              leading: const Icon(Icons.search_rounded),
                              trailing: [
                                if (searching)
                                  IconButton(
                                    tooltip: 'Clear',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: _clearSearch,
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _query = value),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Badge(
                            isLabelVisible: activeFilters.isNotEmpty,
                            label: Text('${activeFilters.length}'),
                            child: IconButton.filledTonal(
                              tooltip: 'Filters',
                              style: IconButton.styleFrom(
                                fixedSize: const Size(56, 56),
                              ),
                              icon: const Icon(Icons.tune_rounded),
                              onPressed: () => showFiltersSheet(context),
                            ),
                          ),
                        ],
                      ),
                      if (activeFilters.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final f in activeFilters)
                              InputChip(
                                label: Text(f.label),
                                onDeleted: () => state.setFilter(f, false),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (searching)
                ..._buildSearchResults(theme, state)
              else
                ..._buildBrowse(theme, state),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSearchResults(ThemeData theme, AppState state) {
    final results = _searchResults(state);
    if (results.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_off_rounded,
                    size: 48, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(height: 12),
                Text('No recipes match "${_query.trim()}"',
                    style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ),
      ];
    }
    return [
      _SectionHeader(
        title:
            '${results.length} ${results.length == 1 ? 'result' : 'results'}',
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        sliver: SliverList.separated(
          itemCount: results.length,
          itemBuilder: (_, i) =>
              MealCard(meal: results[i], heroScope: 'search'),
          separatorBuilder: (_, __) => const SizedBox(height: 12),
        ),
      ),
    ];
  }

  List<Widget> _buildBrowse(ThemeData theme, AppState state) {
    final quick = _quickMeals(state);
    return [
      if (quick.isNotEmpty) ...[
        const _SectionHeader(title: 'Quick & easy', subtitle: '30 min or less'),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: quick.length,
              itemBuilder: (_, i) =>
                  MealTile(meal: quick[i], heroScope: 'quick'),
              separatorBuilder: (_, __) => const SizedBox(width: 12),
            ),
          ),
        ),
      ],
      const _SectionHeader(title: 'Categories'),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            childAspectRatio: 1.1,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final category = dummyCategories[index];
              final meals = state.mealsIn(category.id);
              final cover = dummyMeals
                  .where((m) => m.categories.contains(category.id))
                  .firstOrNull;
              return CategoryItem(
                id: category.id,
                title: category.title,
                color: category.color,
                mealCount: meals.length,
                imageUrl: (meals.firstOrNull ?? cover)?.imageUrl,
              );
            },
            childCount: dummyCategories.length,
          ),
        ),
      ),
    ];
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      sliver: SliverToBoxAdapter(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (subtitle != null) ...[
              const SizedBox(width: 8),
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
