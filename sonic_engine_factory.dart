import 'package:flutter/foundation.dart';
import 'sonic_platform_interface.dart';
import 'sonic_android_platform.dart';
import 'sonic_web_platform.dart';
class SonicEngineFactory {
 static SonicPlatformInterface create() => kIsWeb ? SonicWebPlatform() : SonicAndroidPlatform();
}
