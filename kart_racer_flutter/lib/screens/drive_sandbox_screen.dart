import 'dart:math' show atan2;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' as v64;

import '../game/bots/bot_racer.dart';
import '../game/input/input_source.dart';
import '../game/input/keyboard_input.dart';
import '../game/input/touch_input.dart';
import '../game/rendering/interpolation.dart';
import '../game/rendering/kart_scene_view.dart';
import '../game/simulation_host/fixed_step_loop.dart';
import '../game/simulation_host/hud_providers.dart';
import 'hud_overlay.dart';

/// Race screen: wires loop + input + rendering + camera + track +
/// HUD + bots together (APP.md M3 tasks 1-7). Real core step, real
/// input sources, real fixed-step loop, interpolated rendering. The
/// tuning pass is M3 task 8.
class DriveSandboxScreen extends ConsumerStatefulWidget {
  const DriveSandboxScreen({super.key});

  @override
  ConsumerState<DriveSandboxScreen> createState() => _DriveSandboxScreenState();
}

class _DriveSandboxScreenState extends ConsumerState<DriveSandboxScreen> {
  /// Grid start on the start/finish line (M3 task 7): gate 0 exactly,
  /// where core's RaceState documents a racer starts, shifted sideways
  /// by [lane] meters (positive = left of travel).
  static VehicleState _spawnState(TrackData track, double lane) {
    final gate = track.checkpoints.first;
    final travel = track.centerline[1] - track.centerline[0];
    final direction = v64.Vector3(travel.x, 0, travel.z)..normalize();
    // Left of travel for direction (dx, dz) is (dz, 0, -dx): the
    // inverse of the right normal the wall offset uses.
    final left = v64.Vector3(direction.z, 0, -direction.x);
    return VehicleState(
      position: v64.Vector3(
        gate.x + left.x * lane,
        0,
        gate.z + left.z * lane,
      ),
      heading: atan2(travel.x, travel.z),
      speed: 0,
      velocity: v64.Vector3.zero(),
    );
  }

  /// The hand-authored test track from core (M3 task 5): the same
  /// data collision and checkpoints read — the visual track is
  /// generated from it in the renderer.
  final TrackData _track = buildTestTrack();

  final VehicleParams _params = VehicleParams();
  late VehicleState _previous;
  late VehicleState _current;

  /// Lap and checkpoint progress (core), advanced every fixed step.
  RaceState _race = RaceState();

  /// Fixed steps since the loop started: the race timer is this
  /// count × fixedDt — simulation time, never a clock (hard rule 5).
  int _steps = 0;

  /// Headless mode (M3 acceptance): with the renderer off, only the
  /// flutter_scene view leaves the tree — the loop, input, bots and
  /// HUD, all owned here, keep running. Toggle with H.
  bool _rendererOn = true;

  /// Four bots (M3 task 7 asks for 3-5): side lanes beside the
  /// player's lane 0, all spawned on the line. Lazy so [_track] is
  /// initialized first.
  late final List<BotRacer> _bots = [
    for (final lane in const [-1.6, 1.6, -3.2, 3.2])
      BotRacer(lane: lane, initial: _spawnState(_track, lane)),
  ];

  late final TouchInputSource? _touch;
  late final InputSource _input;
  late final FixedStepLoop _loop = FixedStepLoop(onFixedStep: _advance);

  @override
  void initState() {
    super.initState();
    // Swappable input (M3 task 2): touch buttons on phones, keyboard
    // everywhere else. Both produce the same VehicleInput.
    final onTouchDevice =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    _touch = onTouchDevice ? TouchInputSource() : null;
    _input = _touch ?? KeyboardInputSource();
    _current = _spawnState(_track, 0);
    _previous = _current;
    HardwareKeyboard.instance.addHandler(_handleKey);
    _loop.start();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _loop.stop();
    super.dispose();
  }

  /// H toggles headless mode. The KeyEvent API does not expose
  /// auto-repeat, so the first down flips and further downs are
  /// ignored until the key is released.
  bool _headlessKeyHeld = false;

  bool _handleKey(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.keyH) {
      return false;
    }
    if (event is KeyUpEvent) {
      _headlessKeyHeld = false;
      return true;
    }
    if (event is KeyDownEvent && !_headlessKeyHeld) {
      _headlessKeyHeld = true;
      setState(() => _rendererOn = !_rendererOn);
      return true;
    }
    return false;
  }

  /// One fixed step: keep the previous state for interpolation,
  /// advance the player and every bot with the real core step,
  /// update lap progress, and feed the HUD provider — the one-way
  /// host → provider → overlay flow.
  void _advance() {
    _previous = _current;
    // M1's recorded order (CHANGELOG M1 step 6): step, then walls.
    // step() stays track-free; the host owns the collision response,
    // and checkpoints read the clamped position.
    _current = resolveWallCollision(
      step(_current, _input.read(), _params, fixedDt),
      _track,
      _params,
    ).state;
    _race = updateRaceProgress(_race, _current.position, _track);
    for (final bot in _bots) {
      bot.advance(_track, _params);
    }
    _steps++;
    ref
        .read(hudProvider.notifier)
        .feed(
          HudData(
            speedKph: _current.speed.abs() * 3.6,
            lap: _race.lap,
            position: _rank(),
            racers: _bots.length + 1,
            raceSeconds: _steps * fixedDt,
          ),
        );
  }

  /// 1 plus how many racers score ahead of the player; ties share a
  /// rank (everyone starts tied at 0).
  int _rank() {
    final mine = raceScore(_race, _track);
    var ahead = 0;
    for (final bot in _bots) {
      if (raceScore(bot.race, _track) > mine) ahead++;
    }
    return ahead + 1;
  }

  /// What the renderer draws this frame: the state between the last
  /// two fixed ticks, at the loop's alpha.
  VehicleState _renderState() =>
      interpolateState(_previous, _current, _loop.alpha);

  /// The bots' render states, interpolated exactly like the player.
  List<VehicleState> _botRenderStates() => [
    for (final bot in _bots)
      interpolateState(bot.previous, bot.current, _loop.alpha),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Headless mode (M3 acceptance): the renderer is optional.
          // Off, the stage and label below are all that remain — the
          // simulation host underneath keeps stepping.
          if (_rendererOn)
            KartSceneView(
              renderState: _renderState,
              botStates: _botRenderStates,
              track: _track,
            )
          else
            const ColoredBox(color: Colors.black),
          if (!_rendererOn)
            const Center(
              child: Text(
                'Renderer off — simulation still running (H)',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ),
          const HudOverlay(),
          if (_touch != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: TouchControls(source: _touch),
            ),
        ],
      ),
    );
  }
}
