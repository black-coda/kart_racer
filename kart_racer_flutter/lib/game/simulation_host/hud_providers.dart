import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One HUD snapshot (APP.md M3 task 6), fed by the simulation host on
/// every fixed step. Units are display-ready: speed in km/h, time in
/// simulation seconds.
class HudData {
  const HudData({
    this.speedKph = 0,
    this.lap = 0,
    this.position = 1,
    this.racers = 1,
    this.raceSeconds = 0,
  });

  final double speedKph;

  /// Completed laps from core's `RaceState`; the driver is on
  /// `lap + 1`, so the overlay displays that.
  final int lap;

  /// Race position among [racers] participants. The sandbox feeds
  /// 1/1; bots (M3 task 7) make this real.
  final int position;
  final int racers;

  /// Simulation time, not wall time: steps × fixedDt, so it is
  /// deterministic (hard rule 5 — no clock in the simulation).
  final double raceSeconds;
}

/// The HUD's single source of truth. The simulation host writes it,
/// the overlay reads it; neither reaches across to the other.
class HudController extends Notifier<HudData> {
  @override
  HudData build() => const HudData();

  /// Replaces the snapshot. Called from the fixed-step loop; widgets
  /// rebuild on the next frame.
  void feed(HudData data) => state = data;
}

final hudProvider = NotifierProvider<HudController, HudData>(
  HudController.new,
);

/// Race time as `M:SS.t` (tenths): `0:05.3`, `1:15.2`. Rounds to
/// tenths before splitting so `59.96 s` prints `1:00.0`, never
/// `0:60.0`.
String formatRaceTime(double seconds) {
  final tenths = ((seconds < 0 ? 0 : seconds) * 10).round() / 10;
  final minutes = tenths ~/ 60;
  final rest = tenths - minutes * 60;
  return '$minutes:${rest.toStringAsFixed(1).padLeft(4, '0')}';
}
