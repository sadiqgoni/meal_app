import 'package:material_ui/material_ui.dart';

import '../models/dummy_data.dart';
import '../widgets/meal_card.dart';
import '../widgets/meal_image.dart';

class MealDetailArgs {
  const MealDetailArgs(this.mealId, this.heroTag);
  final String mealId;
  final String heroTag;
}

class MealDetailScreen extends StatefulWidget {
  static const routeName = '/meal-detail';

  const MealDetailScreen({super.key});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  /// Ingredients the user has ticked off while cooking.
  final _checked = <int>{};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final args = ModalRoute.of(context)!.settings.arguments as MealDetailArgs;
    final meal = dummyMeals.firstWhere((m) => m.id == args.mealId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: 320,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton.filledTonal(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FavoriteButton(meal: meal),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Hero(
                tag: args.heroTag,
                child: MealImage(meal.imageUrl),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            sliver: SliverList.list(
              children: [
                Text(
                  meal.title,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                MealInfoRow(meal: meal),
                if (meal.dietTags.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in meal.dietTags)
                        Chip(
                          label: Text(tag),
                          avatar: Icon(Icons.eco_rounded,
                              size: 16, color: colors.primary),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 28),
                _SectionTitle(
                  'Ingredients',
                  trailing: '${_checked.length}/${meal.ingredients.length}',
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < meal.ingredients.length; i++)
                        CheckboxListTile(
                          value: _checked.contains(i),
                          onChanged: (v) => setState(
                            () => v! ? _checked.add(i) : _checked.remove(i),
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                          dense: true,
                          title: Text(
                            meal.ingredients[i],
                            style: _checked.contains(i)
                                ? TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                    color: colors.onSurfaceVariant,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const _SectionTitle('Steps'),
                const SizedBox(height: 12),
                for (var i = 0; i < meal.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                          child: Text(
                            '${i + 1}',
                            style: theme.textTheme.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(meal.steps[i],
                                style: theme.textTheme.bodyLarge),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(title,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800)),
        const Spacer(),
        if (trailing != null)
          Text(trailing!,
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}
