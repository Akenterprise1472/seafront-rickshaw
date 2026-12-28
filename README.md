# Seafront Rickshaw

Original Three.js coastal-driving scene, stage 1.

- Metres are the scene's length unit. The rickshaw is approximately 2.65 × 1.30 × 1.78 m; wheel radius is 0.235 m.
- Speed: 10 m/s (36 km/h). Wheel rotation is calculated as distance / radius, never accumulated frame by frame.
- Three.js r170 is locally vendored with its MIT license. No runtime third-party requests.
- The road, camera, vehicle and wheels are computed from absolute time. Static environment tiles repeat every 396 m.
- Play/pause, timeline scrub, single frame stepping, reset and clean PNG frame export.
- Keyboard: Space to play/pause, Left/Right arrow to step, R to restart.

Run a static server in the project directory (e.g. `python -m http.server 8000`) and visit its URL. WebGL2 is required.

## Frame rendering

In browser JavaScript:
```js
window.renderAtTime(5.25); // seconds
window.renderFrame(120, 60); // 2 seconds, exact deterministic frame
```

A URL query `?t=5.25` or `?frame=120&fps=60` opens a paused exact frame. At a fixed viewport and pixel ratio, the scene for a given time does not depend on playback history. The interface previews a two-minute sequence; the rendering API accepts arbitrary non-negative times.
