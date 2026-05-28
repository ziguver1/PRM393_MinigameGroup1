import 'package:flutter/material.dart';

class RacerModel {
  final int id;
  final String name;
  final String emoji;
  final Color color;
  final double odds;
  final String rating;

  RacerModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.odds,
    required this.rating,
  });
}
