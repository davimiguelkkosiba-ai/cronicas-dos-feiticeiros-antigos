import 'package:material_ui/material_ui.dart';

import 'game/smoke_scene.dart';

void main() => runApp(const CronicasApp());

class CronicasApp extends StatelessWidget {
  const CronicasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Crônicas dos Feiticeiros Antigos',
      debugShowCheckedModeBanner: false,
      home: SmokeScene(),
    );
  }
}
