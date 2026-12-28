# Seafront Rickshaw

Original Three.js coastal-driving game, stage 2.

- **Drive:** W/Up accelerates, S/Down or Space brakes, A/Left and D/Right steer. Hold the on-screen buttons on mobile. Reset with R or the reset button. Live physics uses a fixed 120 Hz timestep, steering and acceleration limits.
- **Auto / Frames:** time-only cinematic animation, 36 km/h constant speed. Play/pause, scrub, step frame, reset, and PNG export. Use Space, Left/Right, or R.
- **Sky:** the procedural sky shader is the visible sky and is baked via PMREMGenerator.fromScene into scene.environment in WebGL2. The directional light takes its color from the sky's solar halo.
- A software Canvas2D renderer is used when WebGL2 is unavailable; it approximates sky lighting without PMREM or shadows.
- Metres are the length unit. Rickshaw approx. 2.65 × 1.30 × 1.78 m; wheel radius 0.235 m; road width 7.2 m.
- Three.js r170 is locally vendored with its MIT license. No runtime third-party requests.

Run a static server in the project directory (e.g. `python -m http.server 8000`) and visit its URL.

## Deterministic frame rendering

In browser JavaScript:
```js
window.renderAtTime(5.25); // seconds, enters deterministic frame mode
window.renderFrame(120, 60); // 2 seconds, exact deterministic frame
```

A URL query `?t=5.25` or `?frame=120&fps=60` opens a paused exact frame, while `?mode=auto` starts automatic driving. At a fixed viewport and renderer, Auto mode is independent of playback history. Live Drive mode instead depends on the player's controls.
