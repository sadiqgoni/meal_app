import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/meal.dart';
import '../screens/meal_detail_screen.dart';
import '../state/app_state.dart';
import 'meal_image.dart';

/// [scope] keeps tags unique when the same meal is on screen in two places
/// within one route (e.g. Explore and Favourites tabs).
String mealHeroTag(String scope, String mealId) => 'meal-$scope-$mealId';

void openMeal(BuildContext context, Meal meal, {required String heroScope}) {
  Navigator.of(context).pushNamed(
    MealDetailScreen.routeName,
    arguments: MealDetailArgs(meal.id, mealHeroTag(heroScope, meal.id)),
  );
}

/// Toggles a favourite with haptic feedback and an Undo snackbar.
void toggleFavorite(BuildContext context, Meal meal) {
  final state = AppScope.read(context);
  final added = state.toggleFavorite(meal.id);
  HapticFeedback.lightImpact();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(added
            ? '${meal.title} saved to favourites'
            : '${meal.title} removed from favourites'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => state.toggleFavorite(meal.id),
        ),
      ),
    );
}

/// Heart button. [onPhoto] gives it a dark backdrop for use over images.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.meal, this.onPhoto = false});

  final Meal meal;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isFav = AppScope.of(context).isFavorite(meal.id);

    return IconButton(
      tooltip: isFav ? 'Remove from favourites' : 'Save to favourites',
      onPressed: () => toggleFavorite(context, meal),
      style: IconButton.styleFrom(
        backgroundColor: onPhoto
            ? Colors.black.withValues(alpha: 0.4)
            : colors.secondaryContainer,
      ),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Icon(
          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(isFav),
          color: isFav
              ? Colors.redAccent
              : (onPhoto ? Colors.white : colors.onSecondaryContainer),
        ),
      ),
    );
  }
}

/// Small icon + label, used for duration / difficulty / price.
class MealInfo extends StatelessWidget {
  const MealInfo({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: color)),
      ],
    );
  }
}

class MealInfoRow extends StatelessWidget {
  const MealInfoRow({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        MealInfo(icon: Icons.schedule_rounded, label: meal.durationLabel),
        MealInfo(
            icon: Icons.signal_cellular_alt_rounded,
            label: meal.complexity.label),
        MealInfo(
            icon: Icons.payments_outlined, label: meal.affordability.label),
      ],
    );
  }
}

/// Pill shown on top of a photo, e.g. "Vegan".
class PhotoBadge extends StatelessWidget {
  const PhotoBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Full-width card for meal lists.
class MealCard extends StatelessWidget {
  const MealCard({super.key, required this.meal, required this.heroScope});

  final Meal meal;
  final String heroScope;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tags = meal.dietTags;

    return Card(
      child: InkWell(
        onTap: () => openMeal(context, meal, heroScope: heroScope),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: mealHeroTag(heroScope, meal.id),
                    child: MealImage(meal.imageUrl),
                  ),
                  if (tags.isNotEmpty)
                    Positioned(
                      top: 12,
                      left: 12,
                      right: 64,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [for (final t in tags) PhotoBadge(t)],
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: FavoriteButton(meal: meal, onPhoto: true),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  MealInfoRow(meal: meal),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact card for horizontal carousels.
class MealTile extends StatelessWidget {
  const MealTile({
    super.key,
    required this.meal,
    required this.heroScope,
    this.width = 200,
  });

  final Meal meal;
  final String heroScope;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          onTap: () => openMeal(context, meal, heroScope: heroScope),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Hero(
                  tag: mealHeroTag(heroScope, meal.id),
                  child: MealImage(meal.imageUrl),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    MealInfo(
                        icon: Icons.schedule_rounded,
                        label: meal.durationLabel),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
