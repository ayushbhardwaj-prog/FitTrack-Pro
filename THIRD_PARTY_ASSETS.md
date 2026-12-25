# Third-party assets

Open Exercises Dataset by Laurent Wu\
[https://github.com/laurentwu/open-exercises-dataset](https://github.com/laurentwu/open-exercises-dataset)\
Licensed under Creative Commons Attribution 4.0 International (CC BY 4.0).\
[https://creativecommons.org/licenses/by/4.0/](https://creativecommons.org/licenses/by/4.0/)

## Modifications

The 109 bundled GIF demonstrations in `assets/3d/exercises/open_exercises/` are
copied from the dataset without modification. The 52 newly integrated exercise
records use FitTrack IDs and muscle-group categories; dataset exercise names,
primary and secondary muscles, equipment, step instructions and form tips were
mapped into the existing FitTrack exercise model and guide fields. FitTrack
adds breathing guidance, common-mistake notes and safety tips where the dataset
does not provide those fields. `lib/data/exercise_media.dart` records the
crosswalk from every FitTrack catalog ID to the dataset ID and local GIF path.
The matches use exercise names or aliases, equipment and movement pattern.
