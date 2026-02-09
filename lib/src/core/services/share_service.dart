import 'package:share_plus/share_plus.dart';

class ShareService {
  Future<void> shareProduct(
    String name,
    double price,
    String? description,
  ) async {
    final text =
        'Check out $name for \$$price!\n\n${description ?? "Amazing product available now."}';
    await Share.share(text);
  }
}
