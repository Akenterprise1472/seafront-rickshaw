# Seafront Rickshaw — Bombay 1986

Original low-poly Three.js coastal driving game. Stage 6 is a fictional, Mumbai-inspired 1980s neighbourhood, not a geographic recreation.

## Explore the city
- 161.6 × 238 m playable street network: six longitudinal streets, seven cross streets, 30 city blocks, including 4.8 m narrow gallis.
- Old apartment and shop facades, balconies, shutters, rooftop tanks, period-style parked saloon taxis, a red double-decker bus, street carts, palms, lamps and a waterfront promenade.
- Live minimap displays the connected streets and vehicle heading.
- W/Up accelerates, S/Down or Space brakes; holding brake at rest reverses. A/Left and D/Right steer continuously with a bicycle-model heading. Hold on-screen buttons on mobile. Curb and parked-vehicle collision prevents driving through buildings. R resets.
- Auto / Frames follows an 816 m closed, rounded route at 36 km/h. It includes turns through the bazaar and gallis. Frame stepping, seeking and PNG export remain available. The route clearance was sampled every 0.25 m.

## Wet road
- A reflected camera renders the actual scene to an offscreen texture. An oblique near clip plane excludes geometry below the road, and the road is hidden during the mirror pass.
- Road Fresnel is Schlick: F = 0.02 + 0.98(1 − cos θ)^5, where θ is measured from the road normal. Thus normal-incidence reflectance is 2%, approaching 100% at grazing angles.
- 180 seeded irregular puddles use sharp reflected samples; wet asphalt uses a nine-tap blur. Physical base materials remain lit by the sky; the mirror pass supplies wet-road specular reflection rather than doubling the environment specular.
- Canvas2D fallback projects actual reflected mesh triangles, blurs asphalt, leaves puddles sharp, and applies a row-wise Fresnel approximation. It is not full per-pixel PBR and may have sorting artifacts. WebGL reflection shader is statically checked but not runtime validated in the available browser.

## Wheel-driven puddle spray
- All three tyre contact patches independently intersect the actual puddle polygons. Spray starts only when a moving wheel overlaps a puddle. Large cross-lane puddles near the start make the effect easy to encounter in Drive or Auto.
- Linear drag model: dv/dt = g − kv, with gravity 9.81 m/s² downwards, k = 2.6 s⁻¹ for small drops and k = 0.4 s⁻¹ for large drops. Positions and velocities are evaluated analytically; drops disappear at the ground.
- Drops stretch along their instantaneous velocity by diameter + speed × 0.017 seconds. WebGL uses two dynamic instanced ellipsoid meshes and Canvas2D projects the same trajectories as depth-sorted streaks, including road reflections.
- Auto emits at a fixed 40 Hz lattice and uses stable per-wheel, per-tick seeds; no previous frames are necessary. Drive uses the 120 Hz fixed simulation and the same emission lattice.
- Try `?t=0.85&view=side` for a paused splash. `window.sprayAtTime(t)` returns deterministic droplet positions/velocities; `window.sprayInfo()` reports counts and physical constants.

## Eight vehicle-follow cameras
Choose 360° orbit, rear chase, driver (first person), passenger, front, side, overhead, bumper. V cycles the views. Drag/swipe or look around; scroll/pinch zooms. The 360° toggle follows and revolves at 18° per second. The cockpit shows a dashboard, speedometer and handlebars.

## Lighting and paint
The same procedural sky is visible and PMREM-baked into scene.environment in WebGL2. Sunlight chromaticity matches the solar halo. A 1.5° solar disc uses 36 deterministic soft-shadow visibility taps and procedural sky occlusion. Canvas2D has 36 projected proxy silhouette taps and contact shadows.
Vehicle green/yellow paint uses MeshPhysicalMaterial, 0.2–0.7 procedural roughness, clearcoat 1.0 and clearcoat roughness 0.065–0.32. The fallback approximates paint using flat face shading.

## Deterministic rendering
```js
window.renderFrame(120, 60, {preset: "driver", lookYaw: 10});
window.renderAtTime(18, {preset: "chase"});
window.renderAtTime(25, {preset: "orbit", angle: 45, orbit: true});
```
URL: `?frame=120&view=driver` or `?t=18&view=chase`.
With fixed camera settings, viewport and renderer, Auto mode is independent of playback history. Drive depends on player inputs. Wheel radius 0.235 m; exact wheel angle follows travel distance.
Three.js r170 is vendored under MIT. No runtime third-party requests.
