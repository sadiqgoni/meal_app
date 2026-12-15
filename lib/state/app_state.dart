import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dummy_data.dart';
import '../models/meal.dart';

enum MealFilter {
  glutenFree('Gluten-free', 'Only recipes without gluten'),
  lactoseFree('Lactose-free', 'Only recipes without lactose'),
  vegetarian('Vegetarian', 'No meat or fish'),
  vegan('Vegan', 'No animal products at all');

  const MealFilter(this.label, this.description);
  final String label;
  final String description;

  bool allows(Meal meal) => switch (this) {
        MealFilter.glutenFree => meal.isGlutenFree,
        MealFilter.lactoseFree => meal.isLactoseFree,
        MealFilter.vegetarian => meal.isVegetarian,
        MealFilter.vegan => meal.isVegan,
      };
}

/// Favourites and dietary filters, saved on the device.
class AppState extends ChangeNotifier {
  AppState._(
      this._prefs, Iterable<String> favorites, Iterable<MealFilter> filters)
      : _favoriteIds = LinkedHashSet.of(favorites),
        _filters = Set.of(filters);

  static const _favoritesKey = 'favorite_meal_ids';
  static const _filtersKey = 'meal_filters';

  final SharedPreferencesAsync _prefs;
  final LinkedHashSet<String> _favoriteIds;
  final Set<MealFilter> _filters;

  static Future<AppState> load() async {
    final prefs = SharedPreferencesAsync();
    final favorites = await prefs.getStringList(_favoritesKey) ?? const [];
    final filterNames = await prefs.getStringList(_filtersKey) ?? const [];
    final knownIds = {for (final m in dummyMeals) m.id};
    return AppState._(
      prefs,
      favorites.where(knownIds.contains),
      MealFilter.values.where((f) => filterNames.contains(f.name)),
    );
  }

  // ---- Filters ----

  Set<MealFilter> get filters => UnmodifiableSetView(_filters);

  bool isFilterOn(MealFilter filter) => _filters.contains(filter);

  void setFilter(MealFilter filter, bool on) {
    final changed = on ? _filters.add(filter) : _filters.remove(filter);
    if (changed) _saveFilters();
  }

  void clearFilters() {
    if (_filters.isEmpty) return;
    _filters.clear();
    _saveFilters();
  }

  void _saveFilters() {
    notifyListeners();
    _prefs.setStringList(_filtersKey, [for (final f in _filters) f.name]);
  }

  /// All meals that pass the active filters.
  List<Meal> get meals =>
      dummyMeals.where((m) => _filters.every((f) => f.allows(m))).toList();

  List<Meal> mealsIn(String categoryId) =>
      meals.where((m) => m.categories.contains(categoryId)).toList();

  // ---- Favourites ----

  bool isFavorite(String mealId) => _favoriteIds.contains(mealId);

  int get favoriteCount => _favoriteIds.length;

  /// Saved meals, most recently added first. Not affected by filters.
  List<Meal> get favorites => [
        for (final id in _favoriteIds.toList().reversed)
          dummyMeals.firstWhere((m) => m.id == id),
      ];

  /// Returns true if the meal is now a favourite.
  bool toggleFavorite(String mealId) {
    final added = _favoriteIds.add(mealId);
    if (!added) _favoriteIds.remove(mealId);
    notifyListeners();
    _prefs.setStringList(_favoritesKey, _favoriteIds.toList());
    return added;
  }
}

/// Makes [AppState] available to the widget tree and rebuilds dependents on change.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Access without subscribing to changes, e.g. inside callbacks.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
