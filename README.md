# Seafront Rickshaw — Bombay 1986

Original low-poly Three.js coastal driving game. Stage 7 is a fictional, Mumbai-inspired 1980s neighbourhood, not a geographic recreation.

## Explore the city
- 161.6 × 238 m playable street network: six longitudinal streets, seven cross streets, 30 city blocks, including 4.8 m narrow gallis.
- Old apartment and shop facades, balconies, shutters, rooftop tanks, period-style parked saloon taxis, a red double-decker bus, street carts, palms, lamps and a waterfront promenade.
- Live minimap displays the connected streets and vehicle heading.
- W/Up accelerates, S/Down or Space brakes; holding brake at rest reverses. A/Left and D/Right steer continuously with a bicycle-model heading. Hold on-screen buttons on mobile. Curb and parked-vehicle collision prevents driving through buildings. R resets.
- Auto / Frames follows an 816 m closed, rounded route at 36 km/h. It includes turns through the bazaar and gallis. Frame stepping, seeking and PNG export remain available. The route clearance was sampled every 0.25 m.

## Populated free roam
- Free Roam is the default interactive mode. 72 procedurally animated pedestrians walk sidewalk/promenade loops. 16 autonomous period taxis, saloons, scooters and a bus follow connected left-hand lane loops.
- Moving traffic yields to the player and other traffic in the live fixed-step simulation, and collision checks stop the player from passing through NPC vehicles. Auto mode samples time-only traffic paths with deterministic spacing. This is a simplified traffic system, not a full traffic-rule simulator.
- The minimap marks traffic with orange dots. All 16 traffic routes were sampled for road and parked-vehicle clearance.

## Cinematic frame integration
- 56 distinct scene renders per cinematic output. Centred shutter duration = 0.5 / FPS (1/120 s at 60 FPS); sample the complete vehicle, city traffic, walkers, camera, reflections and spray over that interval.
- A 50 mm f/1.8 aperture has radius 0.0138889 m. Deterministic equal-area disc samples shift the camera along its optical basis, with an off-axis projection correction to keep the vehicle focal plane sharp. Existing framing is preserved using a virtual adjustable film gate; cabin views focus close to the dashboard.
- WebGL uses a linear-space ping-pong target average. Canvas2D renders to an offscreen canvas, converts sRGB to linear RGB, averages all 56, and converts back to sRGB. The preview keeps the live game responsive. Select Auto / Frames then Render cinematic frame · 56×; consecutive frame steps preserve cinematic quality, and Auto PNG capture renders 56 samples before download. Cancel is available.
- Live Free Roam and autoplay use one-sample previews. Full 56-sample rendering is for paused frames and export, and can take several seconds per frame. Full GPU path is not runtime verified in the available browser.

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
await window.renderFrame(120, 60, {preset: "driver", lookYaw: 10}); // 56 samples
window.renderAtTime(18, {preset: "chase"}); // immediate preview
await window.renderAtTime(25, {preset: "orbit", angle: 45, orbit: true, cinematic: true, fps: 60});
```
URL: `?frame=120&view=driver` (56 samples) or `?t=18&view=chase` (preview). Add `quality=preview` to a frame URL for a single-sample preview, or `quality=cinematic` to a time URL. `window.cinemaInfo()` reports integration metadata.
With fixed camera settings, viewport and renderer, Auto mode is independent of playback history. Drive depends on player inputs. Wheel radius 0.235 m; exact wheel angle follows travel distance.
Three.js r170 is vendored under MIT. No runtime third-party requests.


## Major upgrade: Indian Rickshaw Simulator

- Free Roam career mode: passenger hails, pickup (stop within 5.5 m), accept/reject, animated boarding/exiting, navigation, destination drop-off (stop within 6 m), fares, tips, XP, ratings and daily bonus. The first pickup is on the seafront near spawn. Five destination types: station, hospital, school, market and airport stand.
- Economy: local device save, fuel use, repairs at marked stations, paint, rack, Classic and Touring Deluxe unlocks. Sound is opt-in; engine/horn use Web Audio and Hindi dialogue uses the device's speech voices with subtitle fallback. Press H to honk; E to accept/drop off. Use Garage when stopped. Fuel/repair cycles through navigation targets.
- 87 city pedestrians plus the active passenger, 24 traffic vehicles with signal-aware braking, safe-position passing checks and crossing avoidance. Semi-physical bicycle steering, friction, mass, suspension and collision condition damage. All city dimensions are virtual metres, not a recreation of the actual city.
- Procedural PBR material maps, variable facades and signage, street vendors, poles and wires, visible signals, landmark signs, lights, cached PMREM environments for four selectable times of day and a dynamic clock. Compatibility Canvas rendering is a simplified visual fallback; texture maps, actual local lights and PBR are available in WebGL.
- Low / Medium / High / Ultra control resolution, shadow map and draw distance. Static geometry batches, per-actor distance LOD, frustum culling and pooled local lights. No remote texture or model downloads. Full cinematic 56-sample rendering remains available in Auto / Frames; the career state does not alter the deterministic timeline.

This is an original browser-scale simulator, not an AAA-grade full-scale Mumbai recreation. The traffic and physical models are approximations, and speech availability depends on device/browser.

