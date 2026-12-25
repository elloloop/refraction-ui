## Unreleased

- Add `RefractionVideoStage`, the videos of a call as a grid or as one large video with the
  others in a rail, with pinning and zoom.
- Add a raised hand, a shared screen, a menu, `fill` and `labels` to `RefractionVideoTile`,
  and tell a screen reader what a tile shows.
- Add `renderMedia`, `tileBuilder` and `tileLabels` to `RefractionVideoGrid`.
- Change `RefractionVideoTile`: a tile that is both speaking and pinned has the colour of
  speaking, and the ring is inside the tile, in the theme's success colour.
- Change the controls of `RefractionVideoPlayer` to a bar over the picture with a slider
  to seek on, readable on any picture. They work with the keyboard, have names for a
  screen reader, fit a small player and stand still under reduced motion.
- Change a tap on `RefractionVideoPlayer`: while the controls are hidden, the first tap of
  a finger only shows them. It paused the video before. A click of a mouse still does.
- Fix `RefractionVideoPlayer` with a video that cannot be played: it says so. It showed a
  spinner for ever.
- Fix `RefractionVideoPlayer` when its `src` changes, which now loads the other video, and
  when it is removed while a video loads.
- Change `RefractionVideoPlayer` to be 16:9 until the shape of the video is known, also in
  a list.
- Change `RefractionVideoGrid`: a last row that is not full stands in the middle, and the
  grid is as high as its tiles where nothing limits its height. It scrolls otherwise.
- Change `RefractionVideoTile`: the avatar grows with the tile, and the corners are the
  theme's `radiusLg`.
- Add `labels` and `style` to `RefractionVideoPlayer`, and `style` to
  `RefractionVideoGrid`, `RefractionVideoStage` and `RefractionVideoTile`, for the words,
  colours and sizes of each part.
- Need `refraction_ui` 0.53.0 or later, which has the component styles.

## 0.1.1

- Widen `refraction_ui` constraint to `^0.49.0` so apps can resolve the
  0.49.0 core (extended token vocabulary) alongside this package.

## 0.1.0

- Initial release: media/conferencing components extracted from refraction_ui core.
