import 'dart:async';
import 'package:flutter/material.dart';
import '../models/gamification_models.dart';

class GamificationService {
  // Singleton pattern
  static final GamificationService _instance = GamificationService._internal();
  factory GamificationService() => _instance;
  GamificationService._internal();

  // Mock Data
  List<BadgeItem> _badges = [
    BadgeItem(
      id: 'first_sale',
      name: 'First Sale',
      description: 'Completed your first sale!',
      icon: Icons.monetization_on,
      isUnlocked: true, // Mocking one unlocked
      dateUnlocked: DateTime.now().subtract(const Duration(days: 2)),
    ),
    BadgeItem(
      id: 'product_guru',
      name: 'Product Guru',
      description: 'Added 10 products to your store.',
      icon: Icons.inventory_2,
    ),
    BadgeItem(
      id: 'five_star',
      name: 'Five Star',
      description: 'Received 5 five-star reviews.',
      icon: Icons.star,
    ),
    BadgeItem(
      id: 'social_butterfly',
      name: 'Social Butterfly',
      description: 'Shared a product on social media.',
      icon: Icons.share,
    ),
  ];

  List<Challenge> _challenges = [
    Challenge(
      id: 'weekly_sales',
      title: 'Weekly Hustle',
      description: 'Reach \$1,000 in sales this week.',
      currentProgress: 450,
      target: 1000,
      type: ChallengeType.weekly,
    ),
    Challenge(
      id: 'monthly_customers',
      title: 'Customer Magnet',
      description: 'Acquire 50 new customers this month.',
      currentProgress: 12,
      target: 50,
      type: ChallengeType.monthly,
    ),
  ];

  // Stream for notifications
  final _unlockController = StreamController<String>.broadcast();
  Stream<String> get unlockStream => _unlockController.stream;

  List<BadgeItem> get badges => _badges;
  List<Challenge> get challenges => _challenges;

  void checkAction(String actionType) {
    // Determine if action unlocks anything (Simplified mock logic)

    if (actionType == 'share_product') {
      final index = _badges.indexWhere((b) => b.id == 'social_butterfly');
      if (index != -1 && !_badges[index].isUnlocked) {
        _badges[index] = _badges[index].copyWith(
          isUnlocked: true,
          dateUnlocked: DateTime.now(),
        );
        _unlockController.add('Badge Unlocked: Social Butterfly!');
      }
    }

    // Check challenges
    if (actionType == 'add_sale_100') {
      final index = _challenges.indexWhere((c) => c.id == 'weekly_sales');
      if (index != -1 && !_challenges[index].isCompleted) {
        final newProgress = _challenges[index].currentProgress + 100;
        final isCompleted = newProgress >= _challenges[index].target;

        _challenges[index] = _challenges[index].copyWith(
          currentProgress: newProgress,
          isCompleted: isCompleted,
        );

        if (isCompleted) {
          _unlockController.add('Challenge Completed: Weekly Hustle!');
        }
      }
    }
  }
}
