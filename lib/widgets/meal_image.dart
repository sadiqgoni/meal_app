import 'package:material_ui/material_ui.dart';

/// Network photo with a tinted placeholder, fade-in, and an icon on failure.
class MealImage extends StatelessWidget {
  const MealImage(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: child,
          );
        },
        errorBuilder: (context, error, stackTrace) => Center(
          child: Icon(
            Icons.restaurant_rounded,
            size: 40,
            color: colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
