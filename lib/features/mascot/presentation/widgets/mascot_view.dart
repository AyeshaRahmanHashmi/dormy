import 'package:flutter/material.dart';
import 'package:rive/rive.dart' hide Image;

import '../../../../core/config/constants.dart';
import '../../../../core/theme/app_colors.dart';

class MascotView extends StatefulWidget {
  const MascotView({super.key, this.size = 120});

  final double size;

  @override
  State<MascotView> createState() => _MascotViewState();
}

class _MascotViewState extends State<MascotView> {
  // Use FileLoader to load the Rive file
  late final FileLoader _fileLoader;

  @override
  void initState() {
    super.initState();
    _fileLoader = FileLoader.fromAsset(
      Constants.mascotRive,
      riveFactory: Factory.rive,
    );
  }

  @override
  void dispose() {
    _fileLoader.dispose();
    super.dispose();
  }

  Widget _fallback() => Image.asset(
    Constants.mascotPng,
    width: widget.size,
    height: widget.size,
    fit: BoxFit.contain,
    errorBuilder: (_, __, ___) => Icon(
      Icons.pets,
      size: widget.size * 0.6,
      color: AppColors.lavenderDeep,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: RiveWidgetBuilder(
        fileLoader: _fileLoader,
        builder: (context, state) => switch (state) {
          RiveLoading() => _fallback(), // Display fallback image while loading
          RiveFailed() => _fallback(),  // Display fallback image if loading fails
          RiveLoaded() => RiveWidget(
            controller: state.controller,
            fit: Fit.contain,
          ),
        },
      ),
    );
  }
}

