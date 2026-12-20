import 'package:flutter/material.dart';

enum MoodType {
  khush,
  udaas,
  sukoon,
  ghussa,
  pareshan,
  thaka,
}

class MoodInfo {
  final MoodType type;
  final String key;
  final String urduName;
  final String subtitle;
  final String bgImage;
  final String heroImage;
  final String orbImage;
  final String audioAsset;
  final Color accentColor;
  final Color glowColor;
  final IconData icon;

  const MoodInfo({
    required this.type,
    required this.key,
    required this.urduName,
    required this.subtitle,
    required this.bgImage,
    required this.heroImage,
    required this.orbImage,
    required this.audioAsset,
    required this.accentColor,
    required this.glowColor,
    required this.icon,
  });
}

class HadeesWaqia {
  final String id;
  final MoodType mood;
  final String title;
  final String? arabicText;
  final String urduWaqia;
  final String lesson;
  final String narrator;
  final String reference;

  const HadeesWaqia({
    required this.id,
    required this.mood,
    required this.title,
    this.arabicText,
    required this.urduWaqia,
    required this.lesson,
    required this.narrator,
    required this.reference,
  });
}
