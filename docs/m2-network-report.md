# M2 network spike report

Date: 2026-11-30
Status: complete. The developer approved the recommendation on 2026-11-30:
race rooms stay in Serverpod. The same day, the developer set the room
player limit to 4 (code and docs).

## What we measured

The Serverpod server runs a race room that ticks at 30 Hz. Each simulated
player opens the streaming `joinRace` call over a real WebSocket through the
generated `kart_racer_client`, sends one `PlayerInput` per tick, and measures
incoming `RaceSnapshot` traffic for 10 seconds.

The simulation in the room is a **fake** (throttle integrates +Z at 10 m/s).
This spike measures networking only, not physics (APP.md M2 task 3).

Setup:

- Server: `serverpod runner start` in `kart_racer_server`, on the
  developer's machine (macOS). Local-only: the remote-host test (task 6) was
  skipped by developer decision.
- Test client: `kart_racer_flutter/tool/m2_test_client.dart`.
- Bad network: `--delay-ms 50` starts a local TCP proxy that delays every
  byte in both directions by 50 ms (fixed delay, wire level, no root).

## How to reproduce

```sh
cd kart_racer_server && serverpod runner start
cd kart_racer_flutter
dart run tool/m2_test_client.dart                      # baseline, 2 players
dart run tool/m2_test_client.dart --delay-ms 50        # bad network
dart run tool/m2_test_client.dart --players 4          # load (room limit)
dart run tool/m2_test_client.dart --players 4 --delay-ms 50
```

The `--players 8` runs below were taken on 2026-11-30 before the 4-player
cap. With the cap, `--players 8` still runs but prints
`player4..player7: refused — room spike is full` and measures the 4 that
joined.

Raw outputs: `/tmp/m2_baseline.txt`, `/tmp/m2_delay50.txt`,
`/tmp/m2_load8.txt`, `/tmp/m2_load8_delay50.txt`.

## Results (real output, 10 s each)

| Run | RTT min / avg / max (ms) | RTT stddev (ms) | Snapshot interval avg | Missed ticks |
|---|---|---|---|---|
| 2 players, baseline | 3.0 / 20.1 / 49.2 | 5.2 | 33.0 ms | 0 |
| 2 players, +50 ms each way | 111.1 / 125.9 / 386.8 | 17.3 | 33.0 ms | 0 |
| 8 players, baseline | 1.5 / 20.2–23.4 / 47.1 | 5.5–6.5 | 33.0 ms | 0 |
| 8 players, +50 ms each way | 112.9 / 137.6–138.5 / 375.5 | 15.2–15.8 | 33.1 ms | 0 |

Every snapshot in every run carried all players (broadcast check passed).

Notes on the numbers:

- RTT is input-to-ack time, not pure network latency. It includes up to one
  tick of server tick alignment per side, so it is an upper bound.
- The delay proxy added exactly +100 ms to RTT (2 x 50 ms), as expected.
- The high max RTT values (~380 ms) occur at the start and end of a run,
  where stream setup and teardown sit inside the measurement window.
  The stddev (5-18 ms) is the meaningful jitter figure.

## Did the 30 Hz loop keep its timing under load?

Yes. With 8 players in one room:

- Snapshot interval average stayed at 33.0-33.1 ms (30 Hz) for all 8
  players, in both the baseline and the delayed runs.
- Missed server ticks: 0 in all four runs. No snapshot stream showed a
  `serverTick` gap.
- Each player sent 303 inputs and received 295-302 snapshots; the small
  shortfall is the run window, not dropped ticks.

## What bad network did

The fixed 50 ms delay moved RTT from ~20 ms to ~126-138 ms average. The
snapshot cadence did not change (33.0-33.1 ms average), and no tick was
missed. Jitter rose (stddev 5 ms -> 17 ms) because WebSockets run over TCP:
one delayed byte stream delays the frames behind it (APP.md concepts section).
For a 30 Hz arcade racer, ~130 ms RTT with stable cadence is playable;
client-side prediction (M4) exists to hide exactly this.

## Limitations

- Local machine only. No remote host, no real Wi-Fi jitter (the proxy adds
  latency but no jitter). The remote-host run (task 6) was skipped by
  developer decision.
- Fake simulation. The real `kart_racer_core` step will add CPU work per
  tick; tick timing must be re-measured once M4 runs the real room.
- The 8-player runs are a safety margin. On 2026-11-30 the developer set
  the room limit to 4 players, so `RaceRoom.maxPlayers = 4` now refuses
  join number 5 with a typed `RoomFull` error. The current reproduce
  command is `--players 4`.

## Recommendation

**Keep race rooms in Serverpod.** The 30 Hz loop held its timing with 8
players, dropped no ticks, and stayed stable behind a 100 ms added-latency
link. A separate simulation process would add deployment and IPC complexity
that these measurements do not justify.

Condition: re-run this spike with the real `kart_racer_core` simulation
inside the room (M4 task 1-2). If the real step breaks the 33 ms budget,
revisit the decision then.

## Decision

- [x] Developer approves: rooms stay in Serverpod (M4 builds on it) — decided 2026-11-30
- [ ] Developer prefers: separate Dart process for simulation

Follow-up decided with the approval: race rooms are limited to 4 players.
The cap lives in `RaceRoom.maxPlayers` and refuses join number 5 with a
typed `RoomFull(message, maxPlayers)` error.
