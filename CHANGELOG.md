# Changelog

## 2026-11-23 — M0 step 3: flutter_scene
- Added `flutter_scene` 0.24.4 (exact pin) to `kart_racer_flutter`; ran `dart run flutter_scene:init` (hook/build.dart + `flutter_scene_generated/` asset entry). Declined optional agent-skills install.
- Decision: pin exact version per APP.md hard rule 8; recorded pins and test devices (macOS, Pixel 6) in APP.md status tracker.

## 2026-11-23 — M0 step 4: Flutter GPU enabled (macOS)
- Developer already added `FLTEnableFlutterGPU` to `macos/Runner/Info.plist`; verified present in source and built app bundle. No `--enable-impeller` needed (README: default on native since Flutter 3.47).

## 2026-11-23 — M0 step 5: built-in cube renders on macOS
- Added `lib/game/rendering/cube_view.dart` (only file with flutter_scene imports); `main.dart` home now shows it. Built-in `CuboidGeometry` + `PhysicallyBasedMaterial`, no assets. Analyzer + format clean; added `vector_math` dep and used `material_ui` import per project convention.
- Verified live: `flutter run -d macos --debug` logs `pipeline build took ... for PhysicallyBasedMaterial on CuboidGeometry`; screenshot shows the lit cube in the `kart_racer` window.

## 2026-11-23 — M0 step 6: both GLB karts load and spin on macOS
- Registered `assets/3d/` in pubspec; added `lib/game/rendering/models_view.dart` (Scene imports only under game/rendering); home switched to it. `loadScene` for type-1.glb (HotRod) and type-2.glb (Toy Car), side by side, slow Y spin via `SceneView.onTick`. Build hook emitted `scene.type-*.fsceneb`.
- Verified live: two frames show both karts upright (Y-up, wheels on ground), authored scale (no rescale), rotating; analyzer + format clean. Authored bounds: type-1 ≈0.9×0.54×1.4 m, type-2 ≈1.19×0.28×0.49 m.

## 2026-11-24 — M0: guide.html created
- Created `guide.html` (repo root): self-contained milestone report page in ASD-STE100 Simplified Technical English; seeded with M0 progress report (steps 1–7 status, real verification output from prior steps), M1–M6 placeholders.
- Recorded standing rule: after each milestone, write its detailed STE report in `guide.html` (APP.md working protocol item 9; AGENTS.md protocol bullet).

## 2026-11-24 — M0 step: landscape lock for mobile
- Developer confirmed the cube and both GLB karts render on the Pixel 6; skipped the frame-rate test by decision. The only issue was screen orientation (portrait).
- Added `SystemChrome.setPreferredOrientations` (landscapeLeft/landscapeRight) in `main()` before `runApp()` so the first frame is landscape. Analyzer warning about `_logFps` is pre-existing (call still commented out); format clean.
- Updated guide.html M0: phone render marked done, FPS test marked skipped, landscape fix recorded.

## 2026-11-24 — M0 step: README with pinned versions and run commands
- Rewrote `kart_racer_flutter/README.md`: verified pins (Flutter 3.50.1, Dart 3.14.0, Serverpod 4.1.2, flutter_scene 0.24.4), run commands (serverpod runner start, flutter run -d macos, flutter run on Pixel 6, dart test), landscape note, known CI/Flutter version mismatch (CI 3.44.4).
- guide.html M0: README acceptance criterion marked done; only landscape confirmation and status-tracker check-off remain.
- Checked latest package versions: Serverpod 4.1.2 is already latest; flutter_scene 0.24.6 exists (pin is 0.24.4); global serverpod_cli is 4.1.1 vs project 4.1.2.

## 2026-11-25 — M0 step: minimal package upgrade (approved)
- Upgraded flutter_scene 0.24.4 → 0.24.6 (exact pin) and activated global serverpod_cli 4.1.2 to match project packages. Serverpod packages were already latest (4.1.2).
- Verified: `flutter pub get` resolved; `dart analyze` and `dart format` clean; fresh `flutter run -d macos` built and ran — kart renders, log has no errors (screenshot at /tmp/kart_m0_verify.png).
- Finding: only one kart visible in frame after upgrade. Root cause is framing, not the upgrade — models_view.dart camera/positions were committed 2026-11-24 01:38 (after the Nov 23 both-karts check); type-2 at y=0 projects above the top edge. 0.24.5/0.24.6 changelogs only fix cutout-material depth builds; our karts use lit PBR.
- README and guide.html updated to flutter_scene 0.24.6. Developer to decide on camera framing fix.

## 2026-11-25 — M1 step 1: kart_racer_core package created
- Created `kart_racer_core` with `dart create -t package`; added it to the root workspace with `resolution: workspace`; added `vector_math: ^2.4.4` as the only runtime dependency; SDK constraint ^3.12.2 to match the project. Removed the standalone lockfile from `dart create` (workspace owns resolution).
- Verified: root `flutter pub get` → Got dependencies!; `dart test` → All tests passed!; `dart analyze` → No issues found!; imports show only `test` (dev) and self — no Flutter/Serverpod (hard rule 3).

## 2026-11-25 — M1 step 2: vehicle data types
- Added `lib/src/vehicle/`: `VehicleInput` (throttle/steering/brake/drift), `VehicleState` (position/heading/speed/velocity/drifting/boosting), `VehicleParams` (acceleration, braking, topSpeed, turnRate, drag, grip, drift and boost values with placeholder defaults). Exported from `kart_racer_core.dart`; removed template `Awesome`/example scaffolding.
- Documented world conventions in code: Y-up, ground XZ, heading = yaw about +Y (0 → +Z, positive → +X), units m/s/rad. Speed signed (negative = reverse); velocity holds lateral component for drift.
- Verified: `dart analyze` clean, `dart format` clean, `dart test` → 5 tests passed.

## 2026-11-25 — M1 step 3: step() basic handling model
- Added `lib/src/vehicle/vehicle_step.dart`: pure `step(state, input, params, dt)` + `fixedDt = 1/30`. Model order: throttle vs drag (`speed += (throttle*acceleration - drag*speed)*dt`), brake toward zero (no reverse overshoot), top-speed clamp, steering scaled by signed `speed/topSpeed` (standstill → no turn; reverse flips), velocity from heading `(sin h, 0, cos h)*speed`, Euler position integrate on XZ.
- grip/drift/boost params intentionally unused until their milestones (APP.md: drift/boost after basic model tested).
- Added `test/vehicle_step_test.dart`: reaches-but-never-exceeds top speed (+Z straight run), steering at speed vs standstill, braking stops without reversing, no mutation of input state.
- Verified: `dart analyze` clean, `dart format` clean, `dart test` → 10 tests passed.

## 2026-11-25 — M1 step 4: TrackData + test track
- Added `lib/src/track/track_data.dart`: `TrackData` holds unmodifiable centerline/width/checkpoints/leftWall/rightWall lists + `halfWidth` getter; docs state the closed-loop convention (last point connects to first, never repeated).
- Added `lib/src/track/test_track.dart`: `buildTestTrack()` stadium (60 m straights, 15 m radius, 8 m width, 4 checkpoint gates at 0/25/50/75% of loop length). Wall loops offset from the centerline by half width using the right-of-travel normal `(-dz, 0, dx)`; left wall is its negation. Gates placed by cumulative segment length. Exported both from `kart_racer_core.dart`.
- Fixed: `Vector3.lerp` does not exist in vector_math 2.4.4 — gates interpolate component-wise.
- Fixed (root cause): the whole core package now imports `package:vector_math/vector_math_64.dart` instead of `vector_math.dart`. The default entrypoint is the **32-bit** implementation (`Float32List` storage) — track points were silently rounded to float32 (`-42.990379333496094` instead of `-42.99038105676658`), which failed the wall-distance test by ~1e-6. Same dependency, different library file; hard rule 3 unaffected. flutter_scene's `Node.position` stays 32-bit (rendering side converts components in M3).
- Added `test/track_test.dart`: closed loop ≥8 ground points, 8 m width, walls at exactly half width (1e-9 tolerance), 4 distinct ground gates, unmodifiable lists throw `UnsupportedError`.
- Verified: `dart analyze` clean, `dart format` clean, `dart test` → 15 tests passed.

## 2026-11-25 — M1 step 4 follow-up: kart_racer_core becomes its own git repo
- Developer created https://github.com/black-coda/kart_racer_core.git. Core is now standalone: removed `resolution: workspace` from its pubspec (root workspace no longer lists it — root `flutter pub get` / CI must not depend on a directory the root repo does not contain).
- Core verified standalone: `dart pub get` resolves its own graph; `dart analyze`/`dart format` clean; `dart test` → 15 tests passed. Initial commit `63d56a1` pushed to origin/main; package history lives in its own CHANGELOG.md.
- Root repo: recovered the M1 CHANGELOG entries and `kart_racer_flutter/.vscode/settings.json` from the earlier `81314ab` commit (which also held the core files and an accidental empty `.zshrc`); `kart_racer_core/` stays in `.gitignore`. AGENTS.md workspace/current-state sections updated.

## 2026-11-25 — M1 step 5: track queries
- Added `kart_racer_core/lib/src/track/track_queries.dart`: project a position onto the nearest centerline segment (segment index, clamped t, point, forward, signed lateral distance), plus `signedDistanceFromCenter` and `isInsideTrack`. XZ-only, deterministic first-minimum scan, sign convention matches the wall offsets. Exported from `kart_racer_core.dart`.
- Added `test/track_queries_test.dart` (10 tests): projection on/along/off the loop, segment clamping, left/right sign, Y ignored, inside/outside/border, no input mutation.
- Verified in `kart_racer_core/`: `dart analyze --fatal-infos` clean, `dart format` clean, `dart test` → 25 tests passed; imports only `vector_math_64` (hard rule 3).

## 2026-11-27 — M1 step 6: wall collision
- Added `kart_racer_core/lib/src/track/wall_collision.dart`: pure `resolveWallCollision(state, track, params)` — clamp position back to the road edge (same edge as `isInsideTrack`) and scrub speed by `1 - wallFriction` on contact. New `VehicleParams.wallFriction = 0.5`. Decision: `step()` stays track-free; the simulation host applies `step` then `resolveWallCollision` per tick.
- Added `test/wall_collision_test.dart` (9 tests): edge clamping both sides, speed scrub, no-hit/idempotency/no-mutation, 90-tick wall-drive keeps the kart on the track, determinism.
- Verified in `kart_racer_core/`: `dart analyze --fatal-infos` clean, `dart format` clean, `dart test` → 35 tests passed.

## 2026-11-27 — M1 step 7: checkpoints and lap logic
- Added `kart_racer_core/lib/src/race/race_state.dart`: immutable `RaceState` + pure `updateRaceProgress` — arc-interval crossing detection with order enforcement (only the next checkpoint counts), jump rejection (an update spanning two gates credits nothing; skipped gates stay pending), seam wrap for the arc-0 finish gate, backward movement ignored. Lap completes on crossing checkpoint 0 after all others.
- Added `loopLength`, `arcLengthAt`, `pointAtArc` to `track_queries.dart` (used by race logic, tests, later M3 bots).
- Added `test/race_state_test.dart` (10 tests) and `test/scripted_lap_test.dart` — full step→walls→checkpoints pipeline completes a lap in 380 ticks = 12.67 s while staying on the road.
- Verified in `kart_racer_core/`: `dart analyze --fatal-infos` clean, `dart format` clean, `dart test` → 46 tests passed.

## 2026-11-27 — M1 step 8: determinism tests
- Added `kart_racer_core/test/determinism_test.dart` + `test/golden/determinism_golden.json`: fixed 900-tick formula input log (no Random/seed) run through step → walls → checkpoints twice for bit-identical final state, plus a golden comparison (1e-9 tolerance per APP.md determinism rule 5; mismatch prints paste-ready JSON). Golden freezes final state and the counters `wallHits: 733` / `checkpointsCredited: 0`.
- Verified in `kart_racer_core/`: `dart analyze --fatal-infos` clean, `dart format` clean, `dart test` → 48 tests passed.

## 2026-11-27 — M1 step 9: headless lap script
- Added `kart_racer_core/bin/lap_time.dart` (APP.md M1 acceptance criterion): headless scripted run printing lap time. Real output: `lap time: 12.67 s`, `ticks: 380 at 30 Hz`, `top speed: 19.9 m/s`, `wall hits: 0`.
- Verified in `kart_racer_core/`: `dart analyze --fatal-infos` clean, `dart format` clean, `dart test` → 48 tests passed, `dart run bin/lap_time.dart` exits 0.

## 2026-11-27 — M1 complete: guide.html report + status tracker
- Wrote the M1 report in `guide.html` (repo root): badge Complete, goal, completed work (9 steps), 7 decisions, verification with real command output, all 9 acceptance criteria checked, remaining-work note (tuning pass is M3, M2 waits for developer confirmation). Header "Last updated" moved to 2026-11-27.
- Checked `M1: Core package (headless simulation, tests)` in the APP.md status tracker.

## 2026-11-28 — M2 step 1: VERIFY Serverpod 4 streaming API (no code)
- Fetched the official Serverpod 4.1.0 streaming docs: an endpoint method with a `Stream` return type and/or `Stream` parameter is a streaming method; typed end to end; the client call returns a `Stream<T>` directly; each call gets its own Session that closes with the call; WebSocket loss closes both sides; auth is validated when the stream opens; ping interval 30 s (SERVERPOD_WEBSOCKET_PING_INTERVAL); connection failures throw `MethodStreamException` subtypes.
- Inspected this workspace: models are `.spy.yaml` files next to their feature code under `lib/src/` (example: `greetings/greeting.spy.yaml`, `class:` + `fields:`), regenerated into server and client by `serverpod generate` (`config/generator.yaml` points `client_package_path` at `../kart_racer_client`). Generated client already exposes `streamingConnectionTimeout` / `disconnectStreamsOnLostInternetConnection`.
- Decision: M2 will use a streaming method with `Stream<PlayerInput>` in and `Stream<RaceSnapshot>` out (APP.md minimum message set), with a protocol version in the join message. Next step: define the protocol YAML and run generate.

## 2026-11-28 — M2 step 2: protocol messages defined + generated
- Added 7 model files under `kart_racer_server/lib/src/race/` (project convention: `.spy.yaml` next to the feature code): `PlayerInput` (sequence, tick, throttle, steering, brake, drift), `Vec3` (shared x/y/z), `PlayerSnapshot` (playerId, lastProcessedInputSequence, position, heading, velocity, lap, nextCheckpoint), `RaceSnapshot` (serverTick, players), `RaceEvent` + `RaceEventType` enum (countdown, start, lapCompleted, finished, playerLeft — APP.md section 4 minimum set), and the `ProtocolMismatch` exception (message, serverProtocolVersion) for the join handshake. No core-package types on the wire (section 4 separation).
- Verified enum/exception syntax against the current Serverpod 4.1.0 model docs first (`enum:`/`values:`, `exception:`/`fields:`, models anywhere under `lib/`).
- Ran `serverpod generate` (CLI fallback: no `serverpod` MCP in this session; global serverpod_cli 4.1.2 at `~/.pub-cache/bin/serverpod`, not on PATH). Generated 7 classes into `lib/src/generated/race/` (server) and `kart_racer_client/lib/src/protocol/race/` (client), registered in `protocol.dart`.
- Verified: `dart analyze --fatal-infos` and `dart format --set-exit-if-changed .` clean in `kart_racer_server`; `dart analyze --fatal-infos` clean in `kart_racer_client`.

## 2026-11-29 — M2 step 3: RaceRoom with 30 Hz timer
- Added `kart_racer_server/lib/src/race/race_room.dart`: `RaceRoom` holds players in join order (a list, never a hash set), a `Timer.periodic` at 30 Hz (`Duration(microseconds: 33333)`), a tick counter, and a broadcast `Stream<RaceSnapshot>`. Methods: `addPlayer`/`removePlayer` (idempotent), `applyInput` (records latest input per player), `start`/`stop`/`dispose`. Fake simulation per tick: throttle integrates +Z at 10 m/s, steering integrates +X at 5 m/s, `lastProcessedInputSequence` echoes the input's sequence — placeholders fill lap/checkpoint/heading (APP.md M2: measure networking, not physics). Note recorded in code: hard rule 5 constrains kart_racer_core only; the server owns real time.
- Added `test/race_room_test.dart` (4 tests): join-order/idempotent add/unknown-input ignore, snapshots acknowledge input seq 42 and integrate position, cadence ≈30 Hz (loose 5–20 ticks per 350 ms for CI), stop freezes ticks and dispose closes the stream.
- Verified: `dart analyze --fatal-infos` + `dart format` clean; full `dart test` in `kart_racer_server` → 5 tests passed (4 new + greeting integration). One fix during the step: replaced a broken helper reference (`_fakeSnapshotFor`) and an inline-closure list with a straight `for` loop in `_advanceFakePlayers`.

## 2026-11-29 — M2 step 4: RaceEndpoint streaming joinRace
- Added `kart_racer_server/lib/src/race/race_endpoint.dart`: `RaceEndpoint.joinRace(session, protocolVersion, playerId, input: Stream<PlayerInput>) -> Stream<RaceSnapshot>` — the M2 streaming door into the shared room. Version check at the door: wrong `protocolVersion` throws typed `ProtocolMismatch` (travels over the stream as a typed error) before the room is touched. One shared room (`roomId: 'spike'`, lazily created + started on first join; multi-room is M4). Three cleanup paths funnel into one `finally` (client cancel / input stream closed or errored / room closed): cancel input subscription and remove the player. Verified against Serverpod 4.1.2 sources: stream methods generate `MethodStreamConnector` (params + returns), `_StreamComplete` marker is filtered into a clean close, real errors surface typed; `Endpoint` has no shutdown hook in 4.1.2, so the room lives until process exit (noted in code).
- API fixes found by running the generator/analysis: `session.log` is a method (`session.log(msg, level: LogLevel.warning)`), not a logger object with `.info`/`.warning`.
- Added `test/integration/race_endpoint_test.dart` (2 tests): wrong protocol (99) → `emitsError(isA<ProtocolMismatch>())`; two players join → both clients receive snapshots listing both players in join order, alice's input sequence 7 is acknowledged with forward movement, and closing both input streams completes both output streams. Debug finding recorded: a `StreamController` that was never listened to never completes `close()` — the teardown now only awaits controllers that have a listener (`hasListener` guard).
- Regenerated with `serverpod generate` (endpoint + generated client + test tools updated; generated code not hand-edited).
- Verified: `dart analyze --fatal-infos` + `dart format` clean; full `dart test` in `kart_racer_server` → 7 tests passed (4 room + 2 endpoint + 1 greeting).

## 2026-11-29 — M2 step 5: test client (2 players, RTT + snapshot intervals)
- Added `kart_racer_flutter/tool/m2_test_client.dart` (APP.md M2 task 4): CLI script that simulates N players through the generated `kart_racer_client` (real WebSocket, real serialization). Each player: own `Client('http://localhost:8080')` (own socket; verified in serverpod_client 4.1.2 source that the WS opens lazily on the first streaming call, same port, path `/v1/websocket`), `race.joinRace(1, playerId, input)`, one `PlayerInput` per 33.333 ms with sequence + remembered send time, and per-snapshot measurements: RTT (arrival minus send time of the acknowledged sequence; upper bound because of tick alignment — noted in output), snapshot arrival intervals (min/avg/max/stddev), missed ticks (serverTick jumps), and count of snapshots carrying all players (broadcast check). Runs 10 s, closes input stream, waits for server to end the call (2 s timeout, `hasListener` guard on `close()` from step 4's finding), closes the socket via `closeStreamingMethodConnections()`, prints a per-player report, `exit(0)`. Args: `[host] [players]` — player count is there for the 8-player load test in task 5.
- Verified (real output): `dart analyze --fatal-infos tool/m2_test_client.dart` clean, `dart format` clean; `serverpod runner start` in `kart_racer_server` → Runner ready (pid 63935), API http://localhost:8080; `dart run tool/m2_test_client.dart` → player0/player1 each sent 303 inputs, received 301 snapshots (301 with all players), missed ticks 0; RTT min 3.5 / avg 28.4 / max 50.2 ms (player0), min 3.1 / avg 27.9 / max 50.0 (player1); snapshot interval avg 33.0 ms, min ~9.4, max ~55.8, stddev ~5. Note: full `dart analyze` in `kart_racer_flutter` shows 1 pre-existing info in `hook/build.dart` (unrelated to this step, left untouched).
- Server left running for the developer (`serverpod runner stop` to end it).

## 2026-11-30 — M2 step 6: bad-network proxy + load measurements (tasks 5 and 6, local)
- Finished the uncommitted `--delay-ms` work in `kart_racer_flutter/tool/m2_test_client.dart`: a local TCP proxy that delays every byte in both directions (fixed delay, no root, no machine-wide changes; per-pipe closed flag replaces the nonexistent `Socket.destroyed` getter — 3 analyzer errors fixed). Args are now `--host`, `--players`, `--delay-ms`.
- Real measurements against `serverpod runner start` (Serverpod MCP not connected this session, CLI fallback used; runner left running):
  - Baseline 2 players: RTT min 3.0 / avg 20.1 / max 49.2 ms, snapshot interval avg 33.0 ms, 0 missed ticks.
  - 2 players + 50 ms each way: RTT min 111.1 / avg 125.9 ms (+~106 ms = 2×delay), interval avg 33.0 ms, 0 missed ticks.
  - 8 players (load): RTT avg 20–23 ms, interval avg 33.0 ms for all 8, 0 missed ticks, every snapshot carried all 8 players.
  - 8 players + 50 ms each way: RTT avg ~138 ms, interval avg 33.1 ms, 0 missed ticks.
- Verified: `dart analyze --fatal-infos tool/m2_test_client.dart` clean, `dart format` clean.
- Remaining for M2: remote-host run (task 6, needs developer), `docs/m2-network-report.md`, and the rooms-in-Serverpod-vs-separate-process decision (wait for developer).

## 2026-11-30 — Serverpod MCP connected (config fix)
- Root cause why the `serverpod` MCP never connected: `opencode.json` called `serverpod` by bare name, but the global CLI is not on PATH (and `~/.pub-cache/bin/` had been wiped at 15:58 — `global_packages/` and `bin/` emptied, likely by a concurrent pub operation). Re-activated with `dart pub global activate serverpod_cli 4.1.2` and changed the MCP `command` to the absolute binary path plus an absolute `--server-dir`.
- Verified live: `list_mcp_resources` returns the serverpod VM-service resource; `tail_runner_logs` and `tail_server_logs` both return the real tail of the 8-player load run (8 clean stream closes, duration ≈9.75 s). MCP now preferred over CLI per AGENTS.md.

## 2026-11-30 — M2 step 7: docs/m2-network-report.md (tasks 5 and 6 closed)
- Wrote `docs/m2-network-report.md` (APP.md M2 acceptance criterion): setup, reproduce commands, all 4 measurement runs (RTT min/avg/max/stddev, snapshot cadence, missed ticks), the 30 Hz-under-load answer (held at 33.0-33.1 ms with 8 players, 0 missed ticks), bad-network behavior (+100 ms RTT exactly, cadence unchanged, jitter 5→17 ms from TCP head-of-line blocking), limitations (local-only per developer decision — task 6 remote skipped; fake simulation; 8-player cap), and the recommendation: **keep rooms in Serverpod**, conditional on re-running the spike with the real `kart_racer_core` step in M4.
- Report ends with a two-option decision checklist. Per APP.md, waiting for the developer's decision before building on it (M4 depends on it).

## 2026-11-30 — M2 step 8: 4-player room cap (developer decision) + Serverpod approved
- Decisions from the developer: (1) limit race rooms to 4 players, in code and docs; (2) **rooms stay in Serverpod** — the M2 recommendation is approved.
- Added `room_full.spy.yaml` (typed `RoomFull(message, maxPlayers)` exception, same pattern as `ProtocolMismatch`); runner watch-mode regenerated it into server + client (no hand-edited generated code).
- `RaceRoom.maxPlayers = 4` (with decision note in the doc comment); `addPlayer` now returns `bool` — false for a new id when full, still true for re-adding an existing id. `RaceEndpoint.joinRace` throws `RoomFull` before the player is added and before the input stream is listened to (same shape as the `ProtocolMismatch` refusal, so no cleanup path needed); server logs a warning line.
- `m2_test_client.dart`: a refused player now prints `playerN: refused — ... (max 4 players)` instead of crashing `Future.wait` with a stack trace.
- Tests: new room test (4 accepted, 5th refused, count unchanged, re-add allowed when full) + new integration test (4 join, wait for a full-room snapshot, 5th join `emitsError(isA<RoomFull>())`, refused id never appears, all streams closed in finally). Verified: `dart analyze --fatal-infos` + `dart format` clean in server, client, and the tool; `dart test` → **9 passed**.
- Verified end-to-end against the running server: `dart run tool/m2_test_client.dart --players 5` → `player4: refused — room spike is full (max 4 players)` while players 0-3 ran the full 10 s (33.0 ms cadence, 0 missed ticks); MCP `tail_server_logs` shows `refused player player4: room spike is full (4 players)` at warning level.
- Remaining M2 close-out: update `docs/m2-network-report.md` (4-player target, decision checked), M2 report in `guide.html`, check off M2 in APP.md.

## 2026-11-30 — M2 complete: guide.html report + status tracker
- Wrote the M2 report in `guide.html` (repo root): badge Complete, dates 2026-11-28 → 2026-11-30, goal, 10 completed-work items, 6 decisions (rooms in Serverpod approved, 4-player cap, remote skipped, single shared room, RTT upper bound, fake sim until M4), verification with the real numbers from all four runs plus the 5-player refusal, 5 acceptance criteria all checked, remaining-work note (M4 re-runs the spike with the real `kart_racer_core` step). Header "Last updated" moved to 2026-11-30. STE rules applied (short sentences, active voice).
- Updated `docs/m2-network-report.md`: status complete with the 2026-11-30 decisions, reproduce commands switched to `--players 4` (with a note on how `--players 8` behaves now), limitations record the local-only decision and the 4-player cap, decision checklist has the Serverpod box checked.
- Checked `M2: Network spike (can Serverpod host race rooms?)` in the APP.md status tracker.
- Verified: `grep -c "badge complete" guide.html` → 3 (M0, M1, M2); 19 `done` criteria across the three reports; APP.md line 15 now `- [x]`.
