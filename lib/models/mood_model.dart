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
  final String englishName;
  final String englishSubtitle;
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
    required this.englishName,
    required this.englishSubtitle,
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

class MoodLogEntry {
  final String id;
  final String moodKey;
  final String note;
  final DateTime createdAt;

  const MoodLogEntry({
    required this.id,
    required this.moodKey,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'moodKey': moodKey,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MoodLogEntry.fromJson(Map<String, dynamic> json) => MoodLogEntry(
        id: json['id'] as String,
        moodKey: json['moodKey'] as String,
        note: json['note'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
