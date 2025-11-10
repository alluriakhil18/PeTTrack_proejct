// Export the appropriate implementation based on platform
export 'image_service_mobile.dart'
    if (dart.library.html) 'image_service_web.dart';
