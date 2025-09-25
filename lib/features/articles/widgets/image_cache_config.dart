import 'package:cached_network_image/cached_network_image.dart';

class ImageCacheConfig {
  static void configure() {
    // Configure cache settings for better performance
    CachedNetworkImage.logLevel = CacheManagerLogLevel.warning;
  }
  
  static const Duration cacheDuration = Duration(days: 7);
  static const int maxCacheObjects = 200;
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB
}
