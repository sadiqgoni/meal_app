import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../widgets/meal_card.dart';

class CategoryMealsScreen extends StatelessWidget {
  static const routeName = '/category-meals';

  const CategoryMealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, String>;
    final categoryTitle = args['title']!;
    final categoryId = args['id']!;
    final state = AppScope.of(context);
    final meals = state.mealsIn(categoryId);
    final filtered = state.filters.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              categoryTitle,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              meals.length == 1 ? '1 recipe' : '${meals.length} recipes',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: meals.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.no_meals_rounded,
                        size: 56, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text(
                        filtered
                            ? 'No recipes match your filters'
                            : 'No recipes here yet',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      filtered
                          ? 'Try turning off some filters.'
                          : 'Check back soon, or browse another category.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    if (filtered) ...[
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: state.clearFilters,
                        child: const Text('Clear filters'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: meals.length,
              itemBuilder: (_, i) =>
                  MealCard(meal: meals[i], heroScope: 'category'),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
            ),
    );
  }
}
