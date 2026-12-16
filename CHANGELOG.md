# Changes

## 0.3.4

Needs Zenith's add-on API 1.98 (Zenith 0.3.3): an older Zenith says so and leaves the add-on off.

- Camera paths, easing, tracking shots and the AVI writer's headers are worked out in Zenith's C++ library
  (`CinematicCameraNative`); the script copies are gone.
- Licence: GPL-3.0, as Zenith and its other add-ons.

## 0.3.3

- Screenshots go to your Pictures folder, in `Zenith`, by default (Zenith's choice, from the Zenith
  that makes it: the old `user://screenshots/` was a hidden folder, and inside a packaged app *Open
  folder* couldn't open it). The *Screenshots folder* setting still takes them anywhere else.
- Zoomed far out, a screenshot waits for every chunk the camera sees, out to the horizon, while they
  still come (it used to be cut at the view distance and taken after 20 s whatever was missing).

## 0.3.2

Needs Zenith's add-on API 1.6 (a Zenith with `api.view.screenshot`'s `size` option; an older 1.6
build takes every screenshot at the window's size).

- **Screenshot resolution** replaces *Screenshot size*: the window's size, 1080p (1920 × 1080),
  1440p (2560 × 1440), 4K (3840 × 2160), 5K (5120 × 2880) or 8K (7680 × 4320). Zenith draws the
  picture again off screen at that size with the window's look (anti-aliasing, TAA, shadows, levels
  of detail, the Cinematic shaders' passes), framing the window's height, so a window that isn't
  16:9 shows more or less at the sides. On the add-on's page and in the camera window's Shot tab.
- **F12 again cancels** a screenshot being taken (so does Esc): the game let go, everything back,
  nothing saved.
- **The camera holds still while a screenshot is taken**: shots, moves, paths and the free camera
  wait, and the mouse turns nothing, so the picture is framed exactly as it was when you pressed F12.
- Zenith shows the screenshot's progress meanwhile (never in the picture), holds the game in
  single-player too, waits only for what the camera sees (it used to time out after 20 s on the
  whole 41 x 41 chunks), and keeps Screenshot mode's held chunks within their cap.

## 0.3.1

Needs Zenith's add-on API 1.6.

- **Screenshots pause the game** while they are taken (`api.view.screenshot`'s `pause`), and resume
  it after; a game you had paused stays paused. Only on a server Zenith's menu started (Zenith
  resumes over RCON); elsewhere the picture is taken with the game running.
- **The camera button at the top left is gone** (owner's choice). Screenshots are taken with
  <kbd>F12</kbd> and *Take a screenshot* in the camera window's Shot tab.

## 0.3.0

Needs Zenith's add-on API 1.6.

- **Screenshots**: a *Take screenshot* key (<kbd>F12</kbd>), a camera button at the top left shown
  while the add-on has the camera, and *Take a screenshot* in the camera window's Shot tab. Each
  calls Zenith's `api.view.screenshot()`: the interface and the cursor hidden (the button too),
  everything at full detail and every draw distance at its top until it is all drawn, the PNG saved
  on a worker thread, the interface and your settings back, and *Screenshot saved* with *Open
  folder*.
- **Screenshot mode**: a setting that keeps the chunks already loaded while it is on
  (`api.world.hold_chunks`), so a shot after a long flight shows everything flown over.
- *Screenshot size* (the window's, twice or four times it) and a *Screenshots folder*.

## 0.2.0

The first release in this repository: free camera, hiding the interface, overhead timelapses,
tracking shots, preset moves, paths, idle mode, and the camera mode with its recorder; settings on
the add-on's page of Zenith's Add-ons menu (API 1.1).
