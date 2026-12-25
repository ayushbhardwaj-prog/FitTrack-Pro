# FitTrack Pro 3D Exercise Assets — Step 2

## Status

This step prepares the asset pipeline and integration contract. It does **not**
deliver a finished character or any exercise animation. No exercise GLB exists
in the repository, and no animation is claimed as complete.

## Character source and licence

**Recommended source:** create one reusable full-body athlete from the
MakeHuman Community core assets using MPFB (MakeHuman Plugin for Blender).
Shape a neutral, anatomically proportioned adult character in fitted
nonreflective gym clothing, then export a game-ready copy. MPFB can generate
humans, add standard or Rigify rigs, and use IK/FK. This is a pipeline choice;
the actual character appearance and final rig still need artist approval.

- MakeHuman Community says its core graphical assets are **CC0 1.0**, including
  base mesh, targets, skin and clothes: [licence statement](https://www.makehumancommunity.org/about/license.html)
  and [asset licence file](https://github.com/makehumancommunity/makehuman/blob/master/LICENSE.md).
- MakeHuman's FAQ says exported models may be used commercially without
  attribution: [commercial use FAQ](https://www.makehumancommunity.org/makehuman/faq/can_i_sell_models_created_with_makehuman.html).
- MPFB feature set and supported Blender versions are listed on the
  [official Blender Extensions listing](https://extensions.blender.org/add-ons/mpfb/).
  MPFB add-on code is GPL-3.0-or-later; that is separate from the CC0 character
  assets. Record the exact MPFB version, asset pack versions, and their
  individual licences when creating the production character. Do not mix in
  community clothing, hair, props or textures without checking their own
  licence metadata.

This is the most suitable verified starting source found for a reusable,
customizable human with permitted commercial use. It is not a pre-made fitness
athlete or a finished asset. A professional artist should review anatomy,
clothing, rig deformation and exercise form. If realism requirements exceed
what this pipeline produces, commission a model with a written commercial
application licence and retain the signed licence alongside the files.

## Blender and existing workflow check

Blender was **not found** on PATH or in the standard Windows Program Files and
per-user program folders checked for this workspace. MPFB was also not found as
an installed project tool. No source GLB/GLTF, Blender project, animation
authoring script, or exercise asset workflow was found in the repository. No
software or 3D asset was downloaded as part of this step.

Install Blender from the [official download page](https://www.blender.org/download/)
and install MPFB from its official Blender Extensions listing. The current MPFB
listing requires Blender 4.2 or newer. Since Blender is unavailable here, the
following is the manual artist workflow; it is not an automated Blender script.

## Manual Blender production workflow

1. **Create and approve one character.** Use MPFB and its core CC0 assets. Set
   the intended body proportions, neutral expression, simple fitted clothing,
   and a clear silhouette. Avoid loose clothing and accessories that obscure
   joint motion. Save the editable `.blend`, asset/version notes and licence
   records outside the runtime bundle.
2. **Choose and validate the deform rig.** Add a standard MPFB skeleton or
   Rigify rig. Establish a consistent rest pose, root/pelvis, spine, shoulder,
   upper/lower arm, hand, thigh, shin and foot bones. Check skin weights at
   shoulders, elbows, hips and knees using extreme test poses. Keep the final
   exported skeleton identical across the three clips.
3. **Prepare the equipment and set.** Model/import simple barbell and plates;
   for bench press, include a stable bench. Keep props low-poly and give them
   simple materials. Position/parent the bar to hand controls or use a prop rig
   so both hands stay attached throughout the motion. For the squat, bar rests
   across the upper back; do not animate it as a curl bar path.
4. **Animate exercise-specific cycles.** Use Blender keyframes and IK controls,
   with contact constraints as appropriate. Create a seamless cycle with
   deliberate eccentric and concentric phases. Inspect front, side and three-
   quarter views. A qualified fitness professional should review joint paths,
   bar contacts and posture before sign-off.
5. **Bake and export.** Bake rig/control motion to deform bones, include the
   character and exercise props, export glTF Binary (`.glb`) with skinning,
   animations and required materials/textures. Export one exercise per GLB so
   each is independently loadable and can be cached on demand. Do not rely on
   Blender-only procedural materials, constraints or control bones at runtime.
6. **Optimise and validate.** Apply mesh simplification carefully, remove
   hidden/helper geometry and unused bones, pack textures, use a small number
   of 1K or smaller textures, and use JPEG for opaque photographic textures
   and PNG only when alpha is needed. A practical initial mobile target is
   **under 5 MB per GLB**, with a preferred target around 2–3 MB; profile on
   representative low/mid-range devices before locking this budget. Use the
   Khronos glTF Validator and render each export in `<model-viewer>` on target
   Android/iOS devices. Confirm animation names survive export.

## Required exercise clips

Use the exact clip names below (case-sensitive) for the application mapping.
Each is a genuine, separately authored skeletal animation, not a retargeted
unrelated idle/walk clip. Start from a repeatable neutral position and make the
cycle loop cleanly without a sudden jump.

| Asset file | Clip name | Authoring and review criteria |
|---|---|---|
| `barbell_curl.glb` | `barbell_curl` | Standing athlete, symmetrical two-handed grip; wrists remain aligned to the bar; upper arms and elbows stay close to torso; forearms rotate about elbows; controlled curl and slower lowering; no body swing. Keep the feet planted. |
| `squat.glb` | `squat` | Bar held across upper back; hip and knee flexion coordinated; feet remain planted and knees track with toes; torso angle remains controlled; descend to a review-approved depth and return smoothly to standing. Bar follows the torso without drifting. |
| `bench_press.glb` | `bench_press` | Athlete lies on bench with stable feet and supported torso; hands maintain a consistent bar grip; shoulders and elbows move together; bar lowers under control toward chest without intersecting the body, then presses to start. Bench remains static. |

For all three: keep the root stationary, avoid foot sliding and prop separation,
use roughly 3–6 seconds per loop at 24–30 fps as an initial presentation target,
and inspect playback at normal speed and half speed. Adjust poses to the intended
training form and have form reviewed; these are movement briefs, not medical
instruction.

## Flutter / model-viewer integration plan

Keep `lib/screens/exercise_3d_poc_screen.dart` and its Cesium Man URL untouched
for this step. When approved GLBs are delivered:

1. Place them at `assets/models/exercises/barbell_curl.glb`,
   `assets/models/exercises/squat.glb`, and
   `assets/models/exercises/bench_press.glb`, and declare that directory under
   `flutter.assets` in `pubspec.yaml`.
2. Add a separate production exercise viewer that accepts an exercise asset
   path. Pass the selected local asset path to `ModelViewer.src`; keep
   `cameraControls: true`, `autoPlay: false`, and interaction settings matching
   the POC. Do not replace the POC while introducing the viewer.
3. On the model-viewer `load` event, inspect `availableAnimations` and require
   the exact clip name for the selected exercise. Set `animationName` to that
   name, then drive `play()`, `pause()`, `currentTime = 0`, and `timeScale` via
   the existing WebView JavaScript-controller pattern. Treat a missing clip or
   load error as a 3D asset failure, not as success.
4. Reuse the current 2D exercise animation as fallback when the GLB is missing,
   unsupported, fails validation/loading, or does not contain its required
   named clip. Do not alter guide/workout behavior as part of this asset step.
5. Cache/load the selected exercise file rather than loading all three at once.
   Confirm camera orbit/pinch, replay, speed change and lifecycle pause/resume
   on Android and iOS. The current POC supports the WebView JavaScript control
   approach, but does not prove that future GLBs work until these checks pass.

`model_viewer_plus` 1.10.0 documents GLB/glTF rendering and animation support;
its bundled `<model-viewer>` version exposes `availableAnimations`,
`animationName`, `currentTime`, `timeScale`, `play()` and `pause()`. See the
[package docs](https://pub.dev/packages/model_viewer_plus) and
[model-viewer animation API](https://modelviewer.dev/docs/index.html#scenegraph).
This is format/API compatibility, not a verified result for assets that have
not yet been authored.

## Verification and delivery report

| Check | Result |
|---|---|
| Character asset selected | MakeHuman/MPFB is the recommended CC0 source and pipeline. No specific finished character has been created or selected. |
| Source/licence | MakeHuman core assets CC0 1.0; MPFB add-on code GPL-3.0-or-later. Verify any non-core asset separately. |
| Blender availability | Not found on PATH or in standard install locations checked. |
| Exercise animation progress | Briefs and clip contract defined; 0 of 3 actual clips authored. |
| GLB file sizes | No exercise GLBs exist; sizes are not applicable. Initial target: under 5 MB each. |
| Viewer compatibility | POC demonstrates the intended viewer/control API with Cesium Man only. The three exercise assets are unverified because they do not exist yet. |
| Remaining manual work | Install Blender/MPFB, author and approve character/rig/props/three clips, export and optimise each GLB, verify licences, validate files and test playback/rendering on devices. |
| Files added or changed | Added this planning document only. The existing Cesium Man POC, 2D animations, Exercise Guide and workout functionality were not changed for this step. |
