# Changes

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
