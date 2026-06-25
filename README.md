# Noltbook Lab

Reference plugin desk for the Noltbook Plugin Foundation.

This repo is intentionally small so plugin developers can inspect the full flow quickly.

`%noltbook-lab` is intentionally small. It shows the minimum shape an Urbit app needs in order to appear inside Noltbook, open from the Apps tab, contribute an entry to the note artifact menu, publish an interactive app artifact, and communicate through Noltbook's iframe bridge.

This is not a product app. It is a developer-facing example for app/plugin authors.

## What This Proves

- Noltbook can discover an app from `/apps/<desk>/noltbook.json`.
- An app can appear in Noltbook's Apps tab.
- An app can choose its Apps-tab launch mode.
- An app can add an entry to the `+` artifact menu.
- An app can open a private creation/control iframe.
- That private iframe can publish a shared interactive `%app` artifact into the current note.
- A posted app artifact can render as an iframe in the note timeline.
- The iframe can make scoped requests back to its own app through Noltbook.

## Desk Layout

```text
app/noltbook-lab.hoon          Gall agent and HTTP routes
lib/noltbook-lab/index.html    Full app, embedded app, private tool, and artifact UI
desk.bill                      Desk bill
sys.kelvin                     Zuse compatibility
lib/, mar/, sur/               Standard support files copied from %noltbook-dev
```

## Install On A Dev Ship

From dojo:

```hoon
|commit %noltbook-lab
|install our %noltbook-lab
```

Then open:

```text
/apps/noltbook-lab/noltbook.json
/apps/noltbook-lab
```

## Noltbook Manifest

Noltbook discovers plugin capabilities by fetching:

```text
/apps/<desk>/noltbook.json
```

This lab desk serves:

```json
{
  "noltbook": 1,
  "title": "Noltbook Lab",
  "summary": "Reference implementation for Noltbook plugin artifacts.",
  "launch": {
    "href": "/apps/noltbook-lab",
    "target": "embedded"
  },
  "artifact": {
    "label": "Lab Card",
    "href": "/apps/noltbook-lab/embed"
  },
  "actions": [
    {
      "id": "open",
      "kind": "open",
      "label": "Open Lab",
      "href": "/apps/noltbook-lab",
      "target": "embedded"
    }
  ]
}
```

### Launch Targets

`launch.target` controls how the Apps tab opens the app.

```json
{ "target": "new-tab" }
```

Opens the app in a new browser tab.

```json
{ "target": "same-tab" }
```

Navigates the current window to the app. Noltbook adds a `returnTo` URL so the app can link back to the current Noltbook context.

```json
{ "target": "embedded" }
```

Opens the app inside Noltbook in an iframe shell.

## Iframe Modes

The same app page can be used in different Noltbook contexts. Noltbook tells the iframe which mode it is in through `nb:init`.

### `embedded-app`

Opened from the Apps tab inside Noltbook.

Use this for a lightweight full-app surface that should remain visually inside Noltbook.

### `private-tool`

Opened from the note composer `+` artifact menu.

Use this for private creation/control UI. In this mode, the iframe may publish a `%app` artifact into the current note.

### `note-artifact`

Rendered from a posted `%app` artifact in the note timeline, pinned surface, or artifact panel.

Use this for shared interactive note content.

## Bridge Protocol

Messages use `window.postMessage`.

All bridge messages use:

```js
{
  source: "noltbook-plugin",
  protocol: 1,
  session,
  type,
  payload
}
```

Noltbook replies with:

```js
{
  source: "noltbook-host",
  protocol: 1,
  session,
  type,
  payload
}
```

The iframe should first send:

```js
parent.postMessage({
  source: "noltbook-plugin",
  protocol: 1,
  type: "nb:ready"
}, "*");
```

Noltbook responds with `nb:init`.

## `nb:init`

Example payload:

```json
{
  "mode": "private-tool",
  "hostShip": "~zod",
  "noteId": "note-...",
  "replyToEid": null,
  "app": {
    "desk": "noltbook-lab",
    "title": "Noltbook Lab",
    "publisher": null
  },
  "artifact": null,
  "capabilities": {
    "publish": true,
    "request": true,
    "resize": true,
    "close": true
  }
}
```

For `note-artifact`, `artifact` contains the posted artifact data.

## Publishing An Interactive Artifact

Only `private-tool` frames may publish.

```js
send("nb:publish", {
  name: "Lab card",
  data: {
    kind: "lab-card",
    title: "Lab card",
    copy: "A lightweight plugin artifact."
  }
});
```

Noltbook stores this as a `%app` artifact with a descriptor like:

```json
{
  "noltbookApp": 1,
  "app": {
    "desk": "noltbook-lab",
    "publisher": null
  },
  "data": {
    "kind": "lab-card",
    "title": "Lab card",
    "copy": "A lightweight plugin artifact."
  }
}
```

The result arrives as `nb:publish-result`.

## Scoped App Requests

Plugin iframes can request their own app routes through Noltbook:

```js
send("nb:request", {
  requestId: "r1",
  method: "GET",
  path: "/apps/noltbook-lab/api/ping"
});
```

Noltbook only allows requests to the same app desk:

```text
/apps/<same-desk>
/apps/<same-desk>/...
```

Responses arrive as `nb:response`.

## Resize And Close

Artifact frames can request a height:

```js
send("nb:resize", { "height": 480 });
```

Noltbook clamps artifact heights to protect the note layout.

Any frame can request close:

```js
send("nb:close");
```

## Safety Limits

Noltbook enforces several limits around plugin frames:

- Manifest URLs must be same-origin and under `/apps/<desk>`.
- Iframes are sandboxed.
- Artifact payloads are capped at 64 KB.
- Proxy request bodies are capped at 64 KB.
- Proxy responses are capped at 256 KB.
- Requests cannot escape the plugin app's own `/apps/<desk>` route.
- Plugin artifact frames are mounted/unmounted with the note UI lifecycle.

## Relationship To Noltbook APIs And Actors

This repo demonstrates only the plugin iframe/runtime surface.

The broader developer platform also includes:

- Noltbook's same-ship API surface.
- Actor identity and actor permission tooling.
- Actor harness flows in `%noltbook-dev`.

Together, those pieces let developers build richer Noltbook apps: tools like calendars, games, dashboards, bots, and app-specific note workflows.

## Development Notes

This desk is a reference implementation. Keep it small and boring:

- no application-specific business model
- no complex persistent state
- no external frontend dependencies
- no Canvas-style heavy runtime
- no broad Noltbook behavior hidden in the lab

The goal is to show app developers the primitive shape clearly.
