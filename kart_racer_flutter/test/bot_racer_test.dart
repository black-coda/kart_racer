import 'dart:math' show atan2;

import 'package:flutter_test/flutter_test.dart';
import 'package:kart_racer/game/bots/bot_racer.dart';
import 'package:kart_racer_core/kart_racer_core.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  final track = buildTestTrack();
  final params = VehicleParams();

  /// The grid start the screen uses: on gate 0, shifted by [lane].
  VehicleState spawn(double lane) {
    final gate = track.checkpoints.first;
    final travel = track.centerline[1] - track.centerline[0];
    final direction = Vector3(travel.x, 0, travel.z)..normalize();
    final left = Vector3(direction.z, 0, -direction.x);
    return VehicleState(
      position: Vector3(gate.x + left.x * lane, 0, gate.z + left.z * lane),
      heading: atan2(travel.x, travel.z),
      speed: 0,
      velocity: Vector3.zero(),
    );
  }

  group('botInput', () {
    test('drives straight when already aimed down the track', () {
      final input = botInput(spawn(0), track, lane: 0);

      expect(input.throttle, 1);
      expect(input.steering.abs(), lessThan(0.05), reason: 'nearly zero error');
      expect(input.brake, 0);
      expect(input.drift, isFalse);
    });

    test('steers toward the aim: sign follows the heading error', () {
      // Facing 90 degrees left of the travel direction needs a right
      // (negative, toward -pi/2) correction; the mirror needs the
      // opposite. Core's law raises the heading with positive
      // steering, so the sign of the error decides.
      final base = spawn(0);
      final tooFarLeft = VehicleState(
        position: base.position,
        heading: base.heading + 1.5707963267948966,
        speed: 10,
        velocity: base.velocity,
      );
      final tooFarRight = VehicleState(
        position: base.position,
        heading: base.heading - 1.5707963267948966,
        speed: 10,
        velocity: base.velocity,
      );

      expect(botInput(tooFarLeft, track, lane: 0).steering, lessThan(0));
      expect(botInput(tooFarRight, track, lane: 0).steering, greaterThan(0));

      // And one core step actually turns the heading the right way.
      final corrected = step(
        tooFarLeft,
        botInput(tooFarLeft, track, lane: 0),
        params,
        fixedDt,
      );
      expect(corrected.heading, lessThan(tooFarLeft.heading));
    });

    test('always returns a finite input, even far off the track', () {
      final input = botInput(
        VehicleState(
          position: Vector3(500, 0, -500),
          heading: 0,
          speed: 0,
          velocity: Vector3.zero(),
        ),
        track,
        lane: 2,
      );
      expect(input.throttle.isFinite, isTrue);
      expect(input.steering.isFinite, isTrue);
    });
  });

  group('BotRacer', () {
    test('advance moves the bot and keeps every value finite', () {
      final bot = BotRacer(lane: 1.6, initial: spawn(1.6));
      for (var i = 0; i < 90; i++) {
        bot.advance(track, params);
      }

      final moved = bot.current.position - spawn(1.6).position;
      expect(moved.length, greaterThan(1), reason: 'bot must drive');
      expect(bot.current.speed, greaterThan(0));
      expect(bot.current.position.x.isFinite, isTrue);
      expect(bot.current.heading.isFinite, isTrue);
      expect(bot.race.progress, isNotNull);
    });

    test('a bot follows the track and completes a full lap', () {
      final bot = BotRacer(lane: -1.6, initial: spawn(-1.6));
      var worstDeviation = 0.0;

      // 600 steps = 20 simulated seconds: at ~18 m/s over the ~206 m
      // loop a tracking bot laps comfortably; one that drives off
      // into the field never crosses the gates in order and stays
      // at lap 0.
      for (var i = 0; i < 600; i++) {
        bot.advance(track, params);
        if (i % 15 == 0) {
          final deviation = signedDistanceFromCenter(
            track,
            bot.current.position,
          ).abs();
          if (deviation > worstDeviation) worstDeviation = deviation;
        }
      }

      expect(
        bot.race.lap,
        greaterThanOrEqualTo(1),
        reason: 'controller must follow the centerline through all gates',
      );
      expect(
        worstDeviation,
        lessThan(5),
        reason:
            'road half-width is 4 and lanes reach 3.2, so 5 allows ~1.8 m '
            'of tracking error; got $worstDeviation',
      );
      expect(
        bot.wallHits,
        lessThan(10),
        reason:
            'the wall clamp now bounds worstDeviation, so wall contacts are '
            'the real riding-the-wall signal; baseline is 0 per lap, got '
            '${bot.wallHits}',
      );
    });

    test('the wall response clamps a bot back onto the road', () {
      // Spawned 6 m left of the centerline — past the 4 m wall —
      // heading further left. The host applies step then walls
      // (CHANGELOG M1 step 6), so one advance must bring the bot
      // back to at most half width from the centerline.
      final onLine = spawn(0);
      final travel = track.centerline[1] - track.centerline[0];
      final direction = Vector3(travel.x, 0, travel.z)..normalize();
      final left = Vector3(direction.z, 0, -direction.x);
      final escaped = VehicleState(
        position: onLine.position + left * 6,
        heading: atan2(left.x, left.z),
        speed: 15,
        velocity: left * 15,
      );

      final bot = BotRacer(lane: 0, initial: escaped);
      bot.advance(track, params);

      expect(
        signedDistanceFromCenter(track, bot.current.position).abs(),
        lessThanOrEqualTo(track.halfWidth + 1e-9),
        reason: 'the wall clamp must keep the bot on the road',
      );
    });

    test('same state always produces the same race (determinism)', () {
      final a = BotRacer(lane: 1.6, initial: spawn(1.6));
      final b = BotRacer(lane: 1.6, initial: spawn(1.6));
      for (var i = 0; i < 120; i++) {
        a.advance(track, params);
        b.advance(track, params);
      }

      expect(a.current.position.x, b.current.position.x);
      expect(a.current.position.z, b.current.position.z);
      expect(a.current.heading, b.current.heading);
      expect(a.race.lap, b.race.lap);
      expect(a.race.nextCheckpoint, b.race.nextCheckpoint);
    });
  });

  test('raceScore ranks laps first, then arc progress', () {
    final loop = loopLength(track);
    final twoLaps = RaceState(lap: 2, nextCheckpoint: 1, progress: 10);
    final oneLapFar = RaceState(lap: 1, nextCheckpoint: 1, progress: loop - 5);

    expect(raceScore(twoLaps, track), greaterThan(raceScore(oneLapFar, track)));
    expect(raceScore(RaceState(), track), 0, reason: 'no progress yet');
  });
}
