import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rive/rive.dart' hide Image;

import '../../../../core/config/constants.dart';
import '../../../../core/theme/app_colors.dart';

enum MascotAct { talk, point, wave, hop }

/// Tells a [MascotView] what to do: talk, point, wave, hop.
///
/// Flutter draws the body motion (lean, squash, wave, hop) on top of whatever
/// the mascot is showing, and the same request drives your mascot.riv:
///  - talk  -> is_speaking = true plus the mouth-shape inputs 101..112
///  - point / wave / hop -> the `gesture` trigger
class MascotController extends ChangeNotifier {
  MascotAct? act;
  Alignment pointToward = Alignment.centerLeft;
  Timer? _timer;

  void _start(MascotAct a, Duration? autoStop) {
    _timer?.cancel();
    act = a;
    notifyListeners();
    if (autoStop != null) _timer = Timer(autoStop, stop);
  }

  void talk({Duration? forAtMost}) => _start(MascotAct.talk, forAtMost);
  void point({Alignment toward = Alignment.centerLeft}) {
    pointToward = toward;
    _start(MascotAct.point, const Duration(milliseconds: 1700));
  }

  void wave() => _start(MascotAct.wave, const Duration(milliseconds: 1300));
  void hop() => _start(MascotAct.hop, const Duration(milliseconds: 900));

  void stop() {
    _timer?.cancel();
    if (act == null) return;
    act = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Plays assets/rive/mascot.riv (artboard "Character", state machine "InLesson").
/// Fallback chain: Rive -> mascot PNG -> icon, so the UI never breaks.
class MascotView extends StatefulWidget {
  const MascotView({
    super.key,
    this.size = 120,
    this.controller,
    this.greet = false,
    this.tappable = true,
  });

  final double size;
  final MascotController? controller;

  /// Wave once shortly after appearing.
  final bool greet;

  /// Tapping makes the mascot react.
  final bool tappable;

  @override
  State<MascotView> createState() => _MascotViewState();
}

class _MascotViewState extends State<MascotView> with TickerProviderStateMixin {
  late final AnimationController _idle =
  AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  late final AnimationController _burst =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  late MascotController _ctl;
  bool _ownsController = false;

  // Rive (0.14 API)
  File? _file;
  RiveWidgetController? _rive;
  // Cached state-machine inputs by name (typed dynamic so we never depend on class names).
  final Map<String, dynamic> _bools = {};
  final Map<String, dynamic> _numbers = {};
  final Map<String, dynamic> _triggers = {};
  final List<String> _boolsWeSet = [];
  bool _disposed = false;

  Timer? _greetTimer;
  Timer? _lip;
  String? _lastShape;
  int _shapeIndex = 0;
  int _taps = 0;

  @override
  void initState() {
    super.initState();
    _attach(widget.controller);
    _loadRive();
    if (widget.greet) {
      _greetTimer = Timer(const Duration(milliseconds: 900), () {
        if (mounted) _ctl.wave();
      });
    }
  }

  void _attach(MascotController? c) {
    _ownsController = c == null;
    _ctl = c ?? MascotController();
    _ctl.addListener(_onAct);
  }

  @override
  void didUpdateWidget(MascotView old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      _ctl.removeListener(_onAct);
      if (_ownsController) _ctl.dispose();
      _attach(widget.controller);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _greetTimer?.cancel();
    _lip?.cancel();
    _ctl.removeListener(_onAct);
    if (_ownsController) _ctl.dispose();
    _idle.dispose();
    _burst.dispose();
    for (final m in [_bools, _numbers, _triggers]) {
      for (final i in m.values) {
        try {
          i.dispose();
        } catch (_) {}
      }
    }
    _rive?.dispose();
    _file?.dispose();
    super.dispose();
  }

  // ---- Rive ----
  Future<void> _loadRive() async {
    try {
      final file = await File.asset(Constants.mascotRive, riveFactory: Factory.rive);
      if (file == null) return;
      if (_disposed) {
        file.dispose();
        return;
      }
      RiveWidgetController controller;
      try {
        controller = RiveWidgetController(
          file,
          artboardSelector: ArtboardSelector.byName(Constants.mascotArtboard),
          stateMachineSelector: StateMachineSelector.byName(Constants.mascotStateMachine),
        );
      } catch (_) {
        controller = RiveWidgetController(file); // different file: use its defaults
      }
      _file = file;
      _rive = controller;

      // Optional look tweaks (see Constants.mascotLook).
      Constants.mascotLook.forEach((name, value) {
        _number(name)?.value = value;
        _bool(name)?.value = value != 0;
      });
      if (mounted) setState(() {});
    } catch (_) {
      // Keep the PNG fallback.
    }
  }

  dynamic _bool(String name) => _lookup(_bools, name, (sm) => sm.boolean(name));
  dynamic _number(String name) => _lookup(_numbers, name, (sm) => sm.number(name));
  dynamic _trigger(String name) => _lookup(_triggers, name, (sm) => sm.trigger(name));

  dynamic _lookup(Map<String, dynamic> cache, String name, dynamic Function(dynamic) find) {
    final rive = _rive;
    if (rive == null) return null;
    if (cache.containsKey(name)) return cache[name];
    dynamic input;
    try {
      input = find(rive.stateMachine);
    } catch (_) {
      input = null; // no such input in this file
    }
    cache[name] = input;
    return input;
  }

  // Exact input names (case-sensitive), so nothing like "shirt_color" is touched by accident.
  static const _talkBools = ['is_speaking'];
  static const _gestureTriggers = ['gesture'];
  // Mouth-shape inputs (0-100 each). "100" is silence.
  static const _mouthShapes = ['102', '104', '103', '105', '108', '110', '112', '101'];

  void _lipStart() {
    _lip?.cancel();
    final silence = _number('100');
    if (silence == null) return; // file without lip-sync inputs
    silence.value = 0.0;
    _lip = Timer.periodic(const Duration(milliseconds: 130), (_) {
      if (_lastShape != null) _number(_lastShape!)?.value = 0.0;
      _lastShape = _mouthShapes[_shapeIndex++ % _mouthShapes.length];
      _number(_lastShape!)?.value = 100.0;
    });
  }

  void _lipStop() {
    _lip?.cancel();
    _lip = null;
    if (_lastShape != null) _number(_lastShape!)?.value = 0.0;
    _lastShape = null;
    _number('100')?.value = 100.0;
  }

  void _pokeRive(MascotAct? act) {
    if (_rive == null) return;
    for (final name in _boolsWeSet) {
      _bool(name)?.value = false;
    }
    _boolsWeSet.clear();
    _lipStop();
    if (act == null) return;

    if (act == MascotAct.talk) {
      for (final name in _talkBools) {
        final b = _bool(name);
        if (b != null) {
          b.value = true;
          _boolsWeSet.add(name);
        }
      }
      _lipStart();
      return;
    }
    for (final name in _gestureTriggers) {
      _trigger(name)?.fire();
    }
  }

  // ---- Flutter-side motion ----
  void _onAct() {
    final act = _ctl.act;
    _pokeRive(act);
    switch (act) {
      case MascotAct.talk:
        _burst.duration = const Duration(milliseconds: 650);
        _burst.repeat();
      case MascotAct.point:
        _burst.duration = const Duration(milliseconds: 1600);
        _burst.forward(from: 0);
      case MascotAct.wave:
        _burst.duration = const Duration(milliseconds: 1200);
        _burst.forward(from: 0);
      case MascotAct.hop:
        _burst.duration = const Duration(milliseconds: 800);
        _burst.forward(from: 0);
      case null:
        _burst.stop();
        _burst.value = 0;
    }
  }

  void _onTap() {
    if (!widget.tappable) return;
    const cycle = [MascotAct.wave, MascotAct.hop, MascotAct.point];
    switch (cycle[_taps++ % cycle.length]) {
      case MascotAct.wave:
        _ctl.wave();
      case MascotAct.hop:
        _ctl.hop();
      default:
        _ctl.point(toward: _taps.isEven ? Alignment.centerLeft : Alignment.centerRight);
    }
  }

  Matrix4 _transform() {
    final i = _idle.value;
    final b = _burst.value;
    final tau = 2 * math.pi;
    var dy = math.sin(i * tau) * 3;
    var dx = 0.0;
    var rot = 0.0;
    var sx = 1.0;
    var sy = 1 + math.sin(i * tau) * 0.012;

    switch (_ctl.act) {
      case MascotAct.talk:
        sy *= 1 + 0.05 * math.sin(b * tau * 2);
        sx *= 1 - 0.03 * math.sin(b * tau * 2);
        rot = 0.035 * math.sin(b * tau);
      case MascotAct.wave:
        rot = 0.22 * math.sin(b * tau * 3) * (1 - b);
        dy -= 4 * math.sin(b * math.pi);
      case MascotAct.point:
        final e = math.sin(b * math.pi);
        dx = _ctl.pointToward.x * 16 * e;
        rot = _ctl.pointToward.x * 0.16 * e;
        dy -= 6 * e;
      case MascotAct.hop:
        dy -= 24 * math.sin(b * math.pi * 2).abs();
        sy *= 1 + 0.04 * math.sin(b * tau);
      case null:
        break;
    }
    return Matrix4.identity()
      ..translate(dx, dy)
      ..rotateZ(rot)
      ..scale(sx, sy);
  }

  Widget _fallback() => Image.asset(
    Constants.mascotPng,
    width: widget.size,
    height: widget.size,
    fit: BoxFit.contain,
    errorBuilder: (_, __, ___) =>
        Icon(Icons.pets, size: widget.size * 0.6, color: AppColors.lavenderDeep),
  );

  @override
  Widget build(BuildContext context) {
    final rive = _rive;
    final picture = rive == null ? _fallback() : RiveWidget(controller: rive, fit: Fit.contain);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onTap,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: Listenable.merge([_idle, _burst]),
          builder: (context, child) => Transform(
            alignment: Alignment.bottomCenter,
            transform: _transform(),
            child: child,
          ),
          child: picture,
        ),
      ),
    );
  }
}