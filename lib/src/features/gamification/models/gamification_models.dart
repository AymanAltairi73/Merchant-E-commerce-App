import 'package:flutter/material.dart';

enum ChallengeType { weekly, monthly }

class BadgeItem {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final bool isUnlocked;
  final DateTime? dateUnlocked;

  BadgeItem({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.isUnlocked = false,
    this.dateUnlocked,
  });

  BadgeItem copyWith({bool? isUnlocked, DateTime? dateUnlocked}) {
    return BadgeItem(
      id: id,
      name: name,
      description: description,
      icon: icon,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      dateUnlocked: dateUnlocked ?? this.dateUnlocked,
    );
  }
}

class Challenge {
  final String id;
  final String title;
  final String description;
  final double currentProgress;
  final double target;
  final ChallengeType type;
  final bool isCompleted;

  Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.currentProgress,
    required this.target,
    required this.type,
    this.isCompleted = false,
  });

  Challenge copyWith({double? currentProgress, bool? isCompleted}) {
    return Challenge(
      id: id,
      title: title,
      description: description,
      currentProgress: currentProgress ?? this.currentProgress,
      target: target,
      type: type,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
