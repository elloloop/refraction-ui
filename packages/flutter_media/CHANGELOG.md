## Unreleased

- Add `RefractionVideoStage`, the videos of a call as a grid or as one large video with the
  others in a rail, with pinning and zoom.
- Add a raised hand, a shared screen, a menu, `fill` and `labels` to `RefractionVideoTile`,
  and tell a screen reader what a tile shows.
- Add `renderMedia`, `tileBuilder` and `tileLabels` to `RefractionVideoGrid`.
- Change `RefractionVideoTile`: a tile that is both speaking and pinned has the colour of
  speaking, and the ring is inside the tile, in the theme's success colour.
- Need `refraction_ui` 0.52.0-dev.2 or later, which has `RefractionIconButton`.

## 0.1.1

- Widen `refraction_ui` constraint to `^0.49.0` so apps can resolve the
  0.49.0 core (extended token vocabulary) alongside this package.

## 0.1.0

- Initial release: media/conferencing components extracted from refraction_ui core.
