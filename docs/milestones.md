# Milestones

Cross-cutting notes on shipped capabilities across the TendrilMesh ecosystem
(tendrilmesh-node, tendrilmesh-frontend, tendrilmesh-control, tendrilmesh-flutter-toolbox,
node `tendrilmesh-mobile` apps). Mobile app strategy: `docs/mobile-apps.md`.

## Mobile app family

Per-node Flutter apps (`Nodes/<Node>/tendrilmesh-mobile`) scaffolded from
each site-def's `mobile` manifest via
`tendrilmesh-flutter-toolbox/tool/create_node_app.dart`; all run
`TendrilMeshNodeApp` from the toolkit. `tendrilmesh-control-mobile` is the
operator console (editable node URL, superadmin-gated node switching).
Strategy doc: `docs/mobile-apps.md`.

## 2026-11 — First successful end-to-end video call

Phone (BMH `tendrilmesh-mobile` app) ↔ Office (`/office` in the browser) on the
BMH LAN node: ring → answer → live two-way video.

What made it work:

- `call.incoming` / `call.ended` broadcast on `social-updates.{domain}`;
  direct-answer into the stable `conv-{id}` room (no join-button hunt).
- `flutter_webrtc` on Android reports an **empty `streams` array** in
  `onTrack` under Unified Plan — only `event.track` is populated. The
  toolkit now wraps the track in a stream itself; before this fix the
  remote side sat at "connecting…" forever while media actually flowed.
- ICE/connection state transitions log as `MeshVideo: pc N …` for
  logcat diagnosis.

Still open after this milestone: >2-party calls, mid-call reconnect,
audio-only fallback path, OS-level (background) notifications, and
internet calls (needs `video.iceServers` STUN/TURN in the site-def —
both clients already read it).

## Realtime resilience (same period)

- `ReverbBroadcaster` fans every broadcast out to all configured
  endpoints (`REVERB_ENDPOINTS` / `REVERB_FANOUT_HOSTS`); nodes advertise
  ordered `ws_urls` + `ws-urls` meta.
- `WebSocketClient`/`ReverbClient` rotate URLs on failure and resubscribe
  on reconnect — a dead websocket server no longer silences a node.
- All broadcast channels are domain-suffixed so nodes sharing a Reverb
  can't cross-deliver.
