import 'dart:math' show atan2;

import 'package:flutter_scene/scene.dart';
import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math.dart' as vm;

import '../camera/chase_camera.dart';
import 'track_mesh.dart';
import 'track_ribbon.dart';

/// Renderer adapter (APP.md M3 task 3): owns the scene and writes
/// node transforms from the interpolated state the host returns.
/// Read-only over simulation state — it draws, it never simulates.
/// flutter_scene stays inside game/rendering (hard rule 4).
class KartSceneView extends StatefulWidget {
  const KartSceneView({
    super.key,
    required this.renderState,
    required this.botStates,
    required this.track,
  });

  /// The interpolated state to draw this frame. The host closes over
  /// its loop's alpha, so the adapter never sees the loop.
  final VehicleState Function() renderState;

  /// The bots' interpolated states this frame (M3 task 7), one per
  /// bot, drawn as placeholder boxes in distinct colors. The host
  /// builds the list; the adapter only draws it.
  final List<VehicleState> Function() botStates;

  /// Gameplay track data (M3 task 5): the visual track is generated
  /// from this, so mesh and data cannot disagree (hard rule 6).
  final TrackData track;

  @override
  State<KartSceneView> createState() => _KartSceneViewState();
}

class _KartSceneViewState extends State<KartSceneView> {
  /// The state sits at the wheels (y = 0) but the cuboid is centered
  /// on its origin, so lift it by half its height.
  static const _kartHalfHeight = 0.3;

  /// Created inside the guarded init below: `Scene()` needs a GPU
  /// context, so headless it must fail into [_error], not crash the
  /// host during createState.
  Scene? _scene;
  final PerspectiveCamera _camera = PerspectiveCamera();
  final ChaseCamera _chase = ChaseCamera();
  Node? _kart;
  final List<Node> _botKarts = [];
  bool _ready = false;
  String? _error;

  /// One placeholder kart box: 1.0 wide, 0.6 high, 1.6 long — the
  /// length runs along local +Z, the heading-0 forward direction.
  Node _kartNode(vm.Vector4 color) => Node(
    mesh: Mesh(
      CuboidGeometry(vm.Vector3(1.0, 0.6, 1.6)),
      PhysicallyBasedMaterial()..baseColorFactor = color,
    ),
  );

  @override
  void initState() {
    super.initState();
    // Geometry and materials touch the shader bundle, so build them
    // once the engine's static resources are up (same as the M0
    // views). Scene() itself takes a GPU context, so it is created
    // inside the guard too: headless (flutter test) the renderer
    // fails into _error instead of crashing the host in createState.
    Scene.initializeStaticResources()
        .then((_) {
          try {
            final scene = Scene();
            _scene = scene;
            final ground = Node(
              mesh: Mesh(
                CuboidGeometry(vm.Vector3(400, 1, 400)),
                PhysicallyBasedMaterial()
                  ..baseColorFactor = vm.Vector4(0.23, 0.24, 0.26, 1),
              ),
            );
            ground.position = vm.Vector3(0, -0.5, 0); // top face at y = 0

            // Track visuals built from the gameplay data (M3 task 5).
            scene.add(
              trackNode(
                buildRoadRibbon(widget.track),
                color: vm.Vector4(0.13, 0.13, 0.14, 1), // asphalt
              ),
            );
            final wallColor = vm.Vector4(0.9, 0.9, 0.92, 1);
            scene.add(
              trackNode(
                buildWallRibbon(
                  base: widget.track.leftWall,
                  center: widget.track.centerline,
                ),
                color: wallColor,
              ),
            );
            scene.add(
              trackNode(
                buildWallRibbon(
                  base: widget.track.rightWall,
                  center: widget.track.centerline,
                ),
                color: wallColor,
              ),
            );

            // Start/finish line at gate 0. buildTestTrack places gate 0 at
            // centerline[0] (fraction 0), so the first segment gives the
            // travel direction; local +Z faces the heading after yaw, the
            // same convention as the kart box.
            final gate = widget.track.checkpoints.first;
            final travel =
                widget.track.centerline[1] - widget.track.centerline[0];
            final startLine = Node(
              mesh: Mesh(
                CuboidGeometry(vm.Vector3(widget.track.width, 0.06, 0.8)),
                PhysicallyBasedMaterial()
                  ..baseColorFactor = vm.Vector4(0.95, 0.95, 0.95, 1),
              ),
            );
            // Road top is at 0.02, the box half-height is 0.03.
            startLine.position = vm.Vector3(gate.x, 0.05, gate.z);
            startLine.rotation = vm.Quaternion.axisAngle(
              vm.Vector3(0, 1, 0),
              atan2(travel.x, travel.z),
            );
            scene.add(startLine);

            // The player's red kart plus one distinctly colored box per
            // bot (M3 task 7); the list comes from the host.
            _kart = _kartNode(vm.Vector4(0.85, 0.2, 0.2, 1));
            final botColors = [
              vm.Vector4(0.2, 0.45, 0.9, 1), // blue
              vm.Vector4(0.95, 0.8, 0.2, 1), // yellow
              vm.Vector4(0.6, 0.3, 0.85, 1), // purple
              vm.Vector4(0.95, 0.55, 0.15, 1), // orange
              vm.Vector4(0.2, 0.75, 0.5, 1), // green
            ];
            final bots = widget.botStates();
            for (var i = 0; i < bots.length; i++) {
              _botKarts.add(_kartNode(botColors[i % botColors.length]));
            }

            scene.add(ground);
            scene.add(_kart!);
            for (final bot in _botKarts) {
              scene.add(bot);
            }
            if (mounted) setState(() => _ready = true);
          } catch (e) {
            if (mounted) setState(() => _error = '$e');
          }
        })
        .catchError((Object e) {
          // A rejected init future would otherwise become an unhandled
          // async error instead of the visible "Render failed" state.
          if (mounted) setState(() => _error = '$e');
        });
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(child: Text('Render failed: $_error'));
    }
    if (!_ready) {
      return const Center(child: CircularProgressIndicator());
    }
    return SceneView(
      _scene!,
      camera: _camera,
      onTick: (elapsed, deltaSeconds) {
        _applyState(widget.renderState(), deltaSeconds);
      },
    );
  }

  /// Writes the player's and every bot's interpolated state to the
  /// scene. The float64 → float32 conversion happens here: core
  /// states are float64, flutter_scene stores float32 (the conversion
  /// point recorded in M1).
  void _applyState(VehicleState state, double dt) {
    final kart = _kart;
    if (kart == null) return;
    _applyKart(kart, state);
    final bots = widget.botStates();
    for (var i = 0; i < bots.length && i < _botKarts.length; i++) {
      _applyKart(_botKarts[i], bots[i]);
    }

    // Chase camera from game/camera (M3 task 4). The math lives there
    // in plain types; only the writing to flutter_scene's mutable
    // camera fields happens here. The camera object is read after
    // onTick each frame, so this update lands in the same frame.
    final pose = _chase.update(state, dt);
    _camera.position.setValues(
      pose.position.x,
      pose.position.y,
      pose.position.z,
    );
    _camera.target.setValues(pose.target.x, pose.target.y, pose.target.z);
    _camera.fovRadiansY = pose.fovRadians;
  }

  /// Positions one kart box from its state: wheels at the state's
  /// y = 0, yaw from the heading.
  void _applyKart(Node node, VehicleState state) {
    node.position = vm.Vector3(
      state.position.x,
      state.position.y + _kartHalfHeight,
      state.position.z,
    );
    node.rotation = vm.Quaternion.axisAngle(
      vm.Vector3(0, 1, 0),
      state.heading,
    );
  }
}
