import 'package:flutter/material.dart';

import '../widgets/mascot_view.dart';

/// Full-screen mascot preview (handy for testing the .riv file).
class MascotScreen extends StatelessWidget {
  const MascotScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: MascotView(size: 280)),
      );
}
