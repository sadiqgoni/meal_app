// import 'package:flutter/material.dart';
//
// class Category {
//   final String id;
//   final String title;
//   final Color color;
//   const Category({
//     required this.id,
//     required this.title,
//     this.color = Colors.orange,
//   });
// }

import 'package:material_ui/material_ui.dart';

class Category {
  final String id;
  final String title;
  final Color color;

  const Category({
    required this.id,
    required this.title,
    this.color = Colors.orange,
  });
}
