import 'package:kart_racer_core/kart_racer_core.dart';

/// Where the simulation reads its input from (APP.md M3 task 2).
///
/// The simulation polls [read] once per fixed step and never knows
/// which device produced the value, so implementations are swappable:
/// keyboard on desktop, touch buttons on mobile.
abstract class InputSource {
  /// The input the driver holds right now.
  VehicleInput read();
}
