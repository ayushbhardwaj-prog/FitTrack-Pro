# Exercise Guide 3D Feasibility Prototype

## Decision

The isolated prototype uses `model_viewer_plus` 1.10.0. It embeds Google's
`<model-viewer>` component in a Flutter WebView. The package widget provides
GLB loading, touch camera controls and animation selection; the exposed
WebView controller invokes `<model-viewer>`'s JavaScript API for named clip
playback, pause, replay (`currentTime = 0`) and slow motion (`timeScale = 0.5`).
The source still uses the existing exercise guide and 2D painter untouched.

The prototype model is the Khronos glTF Sample Asset **Cesium Man**:

- [Model directory and metadata](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/CesiumMan)
- [GLB file](https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Assets/main/Models/CesiumMan/glTF-Binary/CesiumMan.glb)
- [Asset license](https://github.com/KhronosGroup/glTF-Sample-Assets/blob/main/Models/CesiumMan/LICENSE.md)
- License: CC BY 4.0; the Cesium logo/trademark is excluded. Do not imply
  endorsement. The model metadata describes a skinned character with an
  embedded animation. Its human proportions are suitable for a renderer test,
  but the sample is low-poly and its clip is not an exercise movement.
- The prototype streams this roughly 428 KB model from the Khronos repository;
  no model asset is copied into the application.

## Candidate comparison

| Package | GLB / platforms | Animation controls | Camera and highlighting | Maintenance, license, setup |
|---|---|---|---|---|
| `interactive_3d` 2.6.1 | GLB/glTF; Android Filament and iOS SceneKit | No documented skeletal animation loading, clip selection, play/pause, or speed controls | Gesture camera and zoom; named entity selection and runtime material overrides | Recent releases, MIT; native renderers, but fails the essential animation requirement |
| `three_d_viewer` 0.3.1 | GLB/glTF; Android, iOS, web | Named clip play, pause, and scrubbing; replay can seek to zero. No animation speed/time-scale API | Orbit, zoom, limits, and named mesh material color | MIT; Android min 21, iOS deployment target 15. Package is very low adoption and uses an InAppWebView/local server; no exposed render-disposal or time-scale API was found |
| `model_viewer_plus` 1.10.0 | GLB/glTF; Android, iOS, web | Named clip selection; `<model-viewer>` supports `play()`, `pause()`, `currentTime`, and `timeScale`, accessed through the WebView controller | Touch orbit and zoom; scene-graph material access is available where the model exposes separate materials/meshes | Apache-2.0; about 50k pub.dev downloads, but package's latest release is about a year old and publisher is unverified. Android needs minSdk 24 and local HTTP permission; iOS needs the embedded-view preview flag. The app already resolves minSdk 24 |

`model_viewer_plus` is selected because it is the only candidate with documented
GLB skeletal animation playback plus the speed, clip, camera, and material
controls needed for this feasibility exercise. The package itself does not
offer Dart methods for these animation controls; the prototype uses the
documented JavaScript API over its WebView controller. The underlying WebView
and WebGL path uses more memory and may perform less consistently than a native
renderer, especially on older devices.

Muscle coloring is model-dependent. The Cesium Man sample is a single body mesh,
so this prototype cannot color individual muscles. The final character needs
separate muscle meshes or a suitable segmentation/material setup.

## Running the prototype

Launch with:

```text
flutter run --dart-define=EXERCISE_3D_POC=true
```

The alternate home screen is debug-only. Normal app launches still use the
existing auth gate. Android cleartext access is limited to the local viewer
server's `localhost` and `127.0.0.1` addresses. iOS embedded view support is
enabled in `Info.plist`.

## Validation status

The Samsung device could not be reached in this environment: `adb` is not on
the available command path, and no device bridge is available. The project
Flutter tool also cannot write its SDK cache lockfile in this read-only SDK
location. Android/iOS device rendering, animation playback, gestures and
performance therefore remain unverified and must be checked on a device before
this renderer is considered viable for production.
