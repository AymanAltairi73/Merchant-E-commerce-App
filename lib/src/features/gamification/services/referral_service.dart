import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class ReferralService {
  // Mock Data
  final String _referralCode = 'MERCHANT2024';
  final String _baseUrl = 'https://merchant-app.com/invite/';

  String get referralLink => '$_baseUrl$_referralCode';

  // In a real app, this would be fetched from backend
  int _referralPoints = 1200;
  int get referralPoints => _referralPoints;

  Future<void> copyLink() async {
    await Clipboard.setData(ClipboardData(text: referralLink));
  }

  Future<void> shareLink() async {
    await Share.share(
      'Join me on Merchant App! Use my code $_referralCode to get started: $referralLink',
    );
  }

  // Simulator for testing
  bool simulateReferral() {
    _referralPoints += 500;
    return true; // Returns true if invite accepted (mock)
  }
}
