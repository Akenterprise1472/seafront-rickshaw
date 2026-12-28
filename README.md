# Seafront Rickshaw

Original Three.js coastal-driving game, stage 4.

## Driving
- **Drive:** W/Up accelerates, S/Down or Space brakes, A/Left and D/Right steer. Hold the on-screen buttons on mobile. Reset with R or the reset button. Live physics uses a fixed 120 Hz timestep.
- **Auto / Frames:** time-only cinematic animation, 36 km/h constant speed. Play/pause, scrub, step frame, reset, and PNG export.

## Eight vehicle-follow cameras
- Select Orbit, Rear chase, Driver (first person), Passenger seat, Front follow, Side profile, Overhead or Bumper. V cycles the views.
- Drag/swipe to orbit or look around inside the cabin, vertical drag adjusts elevation, scroll/pinch zooms. The driver camera shows the dashboard, speedometer and steering controls.
- Camera arrow buttons rotate 30° at a time. The **360°** toggle automatically revolves around the rickshaw at 18°/second while it follows the vehicle. The crosshair resets the view.
- Angle zero is the rear chase view; 180° is the front. The camera tracks position and heading, not a stationary world point.

## Lighting
- The same procedural sky shader is visible and baked via `PMREMGenerator.fromScene` into `scene.environment` in WebGL2. Sunlight color matches its halo.
- The 1.5° angular-diameter sun uses a 0.75° half-angle. GPU directional contact-hardening shadows use a blocker-distance estimate and a deterministic average of 36 equal-area solar disc visibility taps per rendered frame (PCSS approximation).
- Vehicle-local procedural sky occlusion attenuates indirect diffuse and specular light under the chassis, wheel contact points, and sheltered cabin.
- Canvas2D fallback uses 36 projected proxy-silhouette samples averaged into a soft ground shadow, plus layered contact shadows. It does not perform PMREM or full GPU shadow mapping.

## Physical paint
- All opaque primitive materials use MeshPhysicalMaterial. Green/yellow bodywork has clearcoat 1.0, base roughness 0.2–0.7 and deterministic vehicle-local procedural dust, flecks and scratches. Clearcoat roughness varies from 0.065 to 0.32 with wear. The Canvas2D fallback approximates the finish with face shading and visible scuffs rather than full physically based reflections.

## Frame rendering
In browser JavaScript:
```js
window.renderAtTime(5.25, {angle: 180, elevation: 22, distance: 8, orbit: false});
window.renderFrame(120, 60, {angle: 45, elevation: 19, orbit: true});
window.renderFrame(120, 60, {preset: "driver", lookYaw: 10, lookPitch: -5});
```
URL: `?frame=120&fps=60&angle=180&elevation=22&distance=8` or `?t=5&orbit=1`, or `?frame=120&view=driver`.
With a fixed camera configuration, viewport and renderer, Auto mode is independent of playback history. Live Drive mode depends on player input.

Metres are the scene length unit. Rickshaw approx. 2.65 × 1.30 × 1.78 m; wheel radius 0.235 m; road width 7.2 m. Three.js r170 is locally vendored with the MIT license. No runtime third-party requests.
