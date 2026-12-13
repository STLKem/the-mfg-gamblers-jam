# UI Scaling

The project uses a 1920x1080 design size with `canvas_items` stretching and a `keep` aspect ratio. 2D UI scales uniformly with the window; other aspect ratios use letterboxing instead of cropping the layout. Prefer anchors and containers for new UI rather than adding resolution-specific offsets.

# Settings Menu

`SettingsMenu.exit_pressed` is emitted when the player presses **EXIT**.

Settings are saved to `user://settings.cfg` by the `SettingsManager` autoload and applied when the game starts. **Reset defaults** restores the built-in values.

Available categories:
- **Gameplay:** mouse and controller sensitivity.
- **Accessibility:** inverted vertical look.
- **Sound:** Master, Music, and SFX volume.
- **Graphics:** fullscreen, V-sync, window resolution, and FPS limit. Set the FPS limit to `0` for no cap. Windowed resolution requests are applied exactly and centered when they fit; if larger than the usable screen area, the window stays at the requested size and may extend beyond the screen. The Graphics panel shows the actual client size. Fullscreen uses the display's native resolution.

To add a setting, add its component under the relevant category in `settings_menu.tscn`, assign its setting key and ranges, and handle its `value_change` signal in that category's script. Sliders and checkboxes include the configured setting key in the signal; value boxes emit the selected integer. Apply and persist values through `SettingsManager`.

# Pause Menu

Signals for menus managment:
	- `resume_button_pressed()` it will activate after pressing resume button in pause menu
	- `open_settings_button_pressed()` it will activate after pressing settings button in pause menu'
	- `quit_game_button_pressed()` it will activate after pressing quit button in pause menu'
	All of those signals are in `PauseMenu` node inside main game tree

# Linked Images

LinkedImages signals:
	- `all images shown()`, is is emitted when all the images are shown
Is created to be used inside the GameTree.

How to use?
- Add a node from the editor (add a scene)
- Inside the node you can add images that will be shown. The images added will be shown in that order
- After you did that, the only thing left to make it work is to show it
