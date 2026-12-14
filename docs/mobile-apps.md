# Mobile app strategy

Two Flutter app families, both built on **tendrilmesh-flutter-toolbox**
(`tendrilmesh_node.dart` barrel → `TendrilMeshNodeApp`/`NodeAppConfig`). Web apps
remain WASM bundles (frontend/dashboard/domicile/office); mobile is
native Flutter.

## 1. Node apps — `Nodes/<Node>/tendrilmesh-mobile`

One thin shell per node, generated from the node's **site definition**.
The site-def carries a `mobile` manifest:

```json
"mobile": {
  "features": ["chat", "calls"],
  "locked": true,
  "download": { "url": "/downloads/bmh.apk", "label": "Get the BMH app" }
}
```

- `features` gates which toolkit surfaces the app exposes (chat, calls).
- `locked` marks the app as the node's official mobile client.
- `download` (optional) advertises the APK — e.g. BMH serves
  `/downloads/bmh.apk` from `storage/downloads/`.

### Scaffolding a new node app

```sh
cd tendrilmesh-flutter-toolbox
dart run tool/create_node_app.dart <node-dir|site-def.json> \
    [--base-url https://example.com] [--name tendrilmesh_x_mobile] \
    [--dir tendrilmesh-mobile] [--no-create]
```

Reads the site-def's `mobile` block + `site.title`/`domain`, writes the
shell, and runs `flutter create` for platform scaffolding (skip with
`--no-create`). Generated so far: `tendrilmesh_bmh_private_mobile`,
`tendrilmesh_allysonvollmer_mobile`, `tendrilmesh_perilravine_mobile`,
`tendrilmesh_thevillage_mobile` — all installed and exercised on-device.

## 2. Control app — `tendrilmesh-control-mobile`

Fleet/operator console. Same `TendrilMeshNodeApp` shell with
`editableNodeUrl: true` (operator can point at any node) and
`gateNodeSwitchOnSuperAdmin: true` — cross-node switching is gated on the
superadmin role. Renamed from `tendrilmesh-mobile` when the per-node app
family took that name.

## Shared infrastructure

- `tendrilmesh_shared/node/` — `api.dart`, `models.dart`, `reverb.dart`
  (promoted out of the toolkit; WASM and Flutter clients share them).
- `tendrilmesh_flutter_toolkit/lib/src/node/` — `node_app.dart` (shell +
  config), `chat_home.dart`, `thread_screen.dart`, `call_screen.dart`,
  `mesh_video_room.dart`, `brand.dart`.
- Realtime: `ReverbClient` accepts the node's ordered `ws_urls` list and
  rotates on failure — same failover contract as the WASM clients.
- Channels are domain-suffixed, so fleet nodes sharing a Reverb can't
  cross-deliver.

## Proven

First successful end-to-end video call (BMH phone app ↔ Office web) —
see `milestones.md`. Still open: >2-party calls, mid-call reconnect,
audio-only fallback, OS-level notifications, internet calls (needs
`video.iceServers` STUN/TURN in the site-def).
