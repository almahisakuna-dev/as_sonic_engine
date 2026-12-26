import 'package:flutter/foundation.dart';
import '../platform/sonic_platform_interface.dart';
import '../platform/sonic_android_platform.dart';
import '../platform/sonic_web_platform.dart';
class SonicEngineFactory {
 static SonicPlatformInterface create() => kIsWeb ? SonicWebPlatform() : SonicAndroidPlatform();
}
