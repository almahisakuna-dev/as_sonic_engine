import 'package:flutter/material.dart';
import 'package:as_sonic_engine/as_sonic_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final engine = await SonicEngine.initialize(
    config: const SonicEngineConfig(backgroundPlayback: false),
  );
  runApp(MaterialApp(home: Demo(engine: engine)));
}

class Demo extends StatelessWidget {
  const Demo({super.key, required this.engine});
  final SonicEngine engine;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('AS Sonic Engine')),
    body: Center(child: ListenableBuilder(
      listenable: engine.state,
      builder: (context, _) => Column(mainAxisSize: MainAxisSize.min, children: [
        Text(engine.state.playback.status.name),
        ElevatedButton(onPressed: () async {
          const url = String.fromEnvironment('AUDIO_URL');
          if (url.isEmpty) return;
          await engine.player.playTrack(const SonicTrack(
            id: 'demo', title: 'Demo', artist: 'AS Music', url: url,
          ));
        }, child: const Text('Play demo URL')),
        ElevatedButton(onPressed: engine.player.toggle, child: const Text('Play / pause')),
      ]),
    )),
  );
}
