# FitTrack Pro 3D Character — Step 4

**Date:** 2026-12-19  
**Status:** First reusable character created; exercise animation is not part of this step.

## Outputs

- Editable Blender project: `assets/3d/character/fittrack_fitness_character.blend` — 6,670,540 bytes (6.36 MiB).
- GLB: `assets/3d/character/fittrack_fitness_character.glb` — 2,625,584 bytes (2.50 MiB).

## Character and source

The character was generated in Blender 5.3.1 with MPFB 2.0.18 using the installed MakeHuman System Assets. It is an adult male with a moderate athletic build, approximately 1.705 m tall, in a neutral A-pose. The character is barefoot and wears a fitted black tee and black shorts. The shorts were made by trimming and closing the hem of the system `male_casualsuit04` garment.

The body, eyes, hair, eyebrows, eyelashes, teeth, and garment are from the MakeHuman System Assets pack. Its official asset listing identifies `male_casualsuit04`, `young_caucasian_male`, `short01`, `low-poly`, `eyebrow001`, `eyelashes01`, and `teeth_base` as CC0 assets: [MakeHuman System Assets listing and licences](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html).

## Rig and export

The editable source contains the MPFB GameEngine humanoid rig with 53 bones, including pelvis, three spine bones, neck, head, clavicles, upper/lower arms, hands and finger chains, thighs, calves, feet, and toe balls. The Blender source retains its shape keys and optimized, packed MakeHuman skin/material textures.

The GLB export copy bakes the selected MPFB phenotype shape-key values and helper mask, then keeps the armature skinning. The GLB uses a glTF-friendly skin diffuse texture connected to base color with opaque alpha, a solid dark hair/eyebrow material, brown eyes, off-white teeth, and black performance-fabric clothing. This material simplification avoids alpha/texture artifacts in the GLB preview while the detailed asset materials remain in the editable Blender file. Character textures are at or below 1024 px; the small brow/lash maps remain 512 px.

## Verification

- Reopened the final GLB in a fresh Blender 5.3.1 scene. The importer completed successfully and recovered 7 character mesh objects plus the armature.
- Imported mesh totals: 23,858 vertices and 40,564 triangles.
- All 7 meshes have an armature modifier targeting the 53-bone rig, and all their vertices have skinning groups.
- Required major joint names are present. The body has non-zero weights for the pelvis, spine, neck, head, clavicles, upper arms, lower arms, hands, thighs, calves, and feet. A 35-degree upper-arm pose check changed 2,666 evaluated body vertices.
- A fresh-scene render of the re-imported GLB showed the full character, black shirt and shorts, skin, hair, and feet without the helper-geometry or alpha artifacts found during early export attempts.
- The GLB contains no animation clips. No exercise animation is claimed as complete.
- The GLB was not loaded through the Flutter `model_viewer_plus` POC in this step. That POC remains unchanged; app-side camera and Android-device validation is still required during integration.

## Warnings and remaining work

- Blender's glTF exporter reports that some source vertices have more than four bone influences. The exported GLB keeps the four strongest influences and normalizes them; the fresh Blender import and pose deformation check passed.
- Exercise-specific barbell curl, squat, and bench-press animation clips, equipment, and animation playback checks remain future work.
- The clothing is adapted from a casual system garment, not a bespoke gymwear asset. The black material and shorts cut make it usable for this character pass; a 3D artist should review clothing fit, facial detail, and movement deformations before production use.
- Flutter `model_viewer_plus` loading, camera interaction, Android hardware performance, and app playback controls have not been verified here.

## Files created

- `assets/3d/character/fittrack_fitness_character.blend`
- `assets/3d/character/fittrack_fitness_character.glb`
- `docs/fittrack_3d_character_step4.md`

No Flutter, workout, exercise-guide, 2D-animation, or Cesium Man POC files were changed for this character work.
