# AS Sonic Engine 1.1.0

**Powered by AS Music** — Flutter audio playback, queue, state, retry, native notification handler and cache lookup. This package is independent of AS Music's backend. No credentials or private endpoints are included.

## Git dependency

```yaml
dependencies:
  as_sonic_engine:
    git:
      url: https://github.com/almahisakuna-dev/as_sonic_engine.git
      ref: v1.1.0
```

Run `flutter pub get`. The tag must exist and private repositories require Git access. No pub.dev publication is performed by the workflow.

## Quick start

```dart
import 'package:as_sonic_engine/as_sonic_engine.dart';

// After WidgetsFlutterBinding.ensureInitialized():
final engine = await SonicEngine.initialize(
  config: const SonicEngineConfig(backgroundPlayback: false),
);
await engine.player.playTrack(SonicTrack(
  id: '1', title: 'My track', artist: 'Artist', url: authorizedAudioUrl,
));
await engine.player.pause();
await engine.player.play();
```

Use `engine.state` as a ChangeNotifier for current track, queue and playback status. Player supports seek, next, previous, speed, stop and toggle. `playTrack` accepts `queue` and `startIndex`. Call `await engine.dispose()` when finished. Use `SonicEngineConfig` to set defaults. `SonicEngineConfig.fromYaml` accepts a YAML string; `loadAsset` requires the host app to declare the asset. The config example is in `config/`.

## Background playback

On Android, enable background playback and notifications in config and follow audio_service's host Android setup (manifest permissions, service, receiver, activity and notification icon). Configure `notificationChannelId`, `notificationChannelName` and `notificationIcon` for your app. The default icon is `mipmap/ic_launcher`; provide a suitable monochrome drawable and set its resource name for production. Follow audio_service setup for iOS before enabling background audio there. Web does not initialize audio_service. See https://pub.dev/packages/audio_service for platform setup. Browser autoplay restrictions apply.

## Scope

Cache manager currently locates existing native cache files; it is not a downloader. Web cache is browser-managed. Playback URLs and authorization are supplied by the host app. No backend, automatic token refresh, ready-made player UI or music catalog is included. Example code is in `example/`.

## Release checks

Run `flutter pub get`, `flutter analyze`, and `flutter pub publish --dry-run`. The workflow does not publish. Test playback, notifications and platform setup in your host app before tagging `v1.1.0`. The package is not verified on a Flutter SDK in the environment where this archive was assembled. See LICENSE and API_TERMS.md for rights.
