import 'package:hive_flutter/hive_flutter.dart';
import '../models/marketplace_case.dart';
import 'constants.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(MarketplaceCaseAdapter());
    Hive.registerAdapter(MarketplaceResponseAdapter());
    await Hive.openBox<MarketplaceCase>(AppConstants.marketplaceBox);
  }

  static Box<MarketplaceCase> get marketplaceBox =>
      Hive.box<MarketplaceCase>(AppConstants.marketplaceBox);
}
