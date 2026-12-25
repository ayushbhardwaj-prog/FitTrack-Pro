# Exercise Guide Coverage

Audit of the current `exerciseDatabase`, guide lookup and exercise animation registry.

| Coverage item | Count |
|---|---:|
| Unique exercises in the existing database | 57 |
| Exercises with a guide returned by stable ID | 57 |
| Exercises with a 2D vector demonstration | 57 |
| Exercises with a verified, attributed video source | 0 |
| Exercises requiring a visual demonstration | 0 |

Twenty guides retain the hand-authored Step 1 instructions. The remaining 37 guides are assembled from the existing exercise name, muscle group and equipment metadata, with movement-family steps, breathing guidance, common mistakes, safety notes and alternatives. No exercise names or workout-history references were changed.

All 57 demonstrations use the Flutter vector painter. No remote video source passed both direct HTTPS metadata and source, attribution and license requirements during this implementation, so no video URLs are registered. If a future verified source is added and cannot load, the detail screen reports the video failure and falls back to that exercise's vector demonstration.

The audit count is calculated from `exerciseDatabase`; its IDs use explicit stable IDs where assigned and the existing deterministic legacy ID fallback otherwise.
