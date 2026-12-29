## 0.3.0

- The player, tiles, grid and stage look and behave like their web versions, with the package's
  own line icons and fonts.
- New `onPinnedIdChange` and `onZoomedIdChange` of `RefractionVideoStage`.
- A screen reader hears a tile by the person's name, and each of its states on its own.
- The video player keeps a 16:9 box for any video.
- The video player and the actions of the stage show no tooltips.
- Fix a list that broke when two participants had one id.
- Needs `refraction_ui` 0.57.0.

## 0.2.0

- Add `RefractionVideoStage`, the videos of a call as a grid or as one large video with the
  others in a rail, with pinning and zoom.
- Add a raised hand, a shared screen, a menu, `fill` and `labels` to `RefractionVideoTile`,
  and tell a screen reader what a tile shows.
- Add `renderMedia`, `renderTile` and `tileLabels` to `RefractionVideoGrid`.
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
- Change the initials of `RefractionVideoTile` to those of a `RefractionAvatar`, the first
  letters of the first and the last word. The avatar leaves room for the name below it, the
  badges have icons of 16, and a pin has no line around it.
- Add `renderTile` and `renderTileActions` to `RefractionVideoStage`. Its rail scrolls by
  whole tiles, and the button of the options is filled while they are open.
- Change `RefractionVideoPlayer`: the time is `0:05 / 1:40`, where it was `00:05 / 01:40`, the
  poster stays until the video first plays, and the controls hide when a mouse leaves. Without
  a `src` or a `controller` it says "Coming soon", where it failed an assertion.
- Add `RefractionVideoState.error`, which `onStateChanged` reports for a video that cannot be
  played. A `switch` over the states without a default needs it.
- Add `size` to `RefractionVideoPlayer`, with `RefractionVideoPlayerSize`, the labels `empty`
  and `time`, and `barBorderWidth`, `barHeight`, `barMargin`, `emptyStyle` and `duration` to its
  style. `controls` and `emptyStyle` are the new names of `showControls` and `errorStyle`,
  which still work and are deprecated.
- Add `duration` to `RefractionVideoTileStyle`.
- Fix the left and right arrow keys in `RefractionVideoPlayer`: they go back and on by 5
  seconds, and follow the direction of the text. Sound that is turned on again is as loud as
  it was.
- Need `refraction_ui` 0.53.0 or later, which has the component styles.

## 0.1.1

- Widen `refraction_ui` constraint to `^0.49.0` so apps can resolve the
  0.49.0 core (extended token vocabulary) alongside this package.

## 0.1.0

- Initial release: media/conferencing components extracted from refraction_ui core.
