// import 'package:flutter/foundation.dart';
//
// enum Complexity {
//   simple,
//   challenging,
//   hard,
// }
//
// enum Affordability {
//   affordable,
//   pricey,
//   luxurious,
// }
//
// class Meal {
//   final String id;
//   final List<String> categories;
//   final String title;
//   final String imageUrl;
//   final List<String> ingredients;
//   final List<String> steps;
//   final int duration;
//   final Complexity complexity;
//   final Affordability affordability;
//   final bool isGlutenFree;
//   final bool isLactoseFree;
//   final bool isVegan;
//   final bool isVegetarian;
//
//   const Meal({
//     required this.id,
//     required this.categories,
//     required this.title,
//     required this.imageUrl,
//     required this.ingredients,
//     required this.steps,
//     required this.duration,
//     required this.complexity,
//     required this.affordability,
//     required this.isGlutenFree,
//     required this.isLactoseFree,
//     required this.isVegan,
//     required this.isVegetarian,
//   });
// }

enum Complexity {
  simple('Simple'),
  challenging('Challenging'),
  hard('Hard');

  const Complexity(this.label);
  final String label;
}

enum Affordability {
  affordable('\$'),
  pricey('\$\$'),
  luxurious('\$\$\$');

  const Affordability(this.label);
  final String label;
}

class Meal {
  final String id;
  final List<String> categories;
  final String title;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> steps;
  final int duration;
  final Complexity complexity;
  final Affordability affordability;
  final bool isGlutenFree;
  final bool isLactoseFree;
  final bool isVegan;
  final bool isVegetarian;

  const Meal({
    required this.id,
    required this.categories,
    required this.title,
    required this.imageUrl,
    required this.ingredients,
    required this.steps,
    required this.duration,
    required this.complexity,
    required this.affordability,
    required this.isGlutenFree,
    required this.isLactoseFree,
    required this.isVegan,
    required this.isVegetarian,
  });

  /// Short dietary labels, most specific first.
  List<String> get dietTags => [
        if (isVegan) 'Vegan' else if (isVegetarian) 'Vegetarian',
        if (isGlutenFree) 'Gluten-free',
        if (isLactoseFree) 'Lactose-free',
      ];

  String get durationLabel {
    if (duration < 60) return '$duration min';
    final h = duration ~/ 60, m = duration % 60;
    return m == 0 ? '$h h' : '$h h $m min';
  }
}
