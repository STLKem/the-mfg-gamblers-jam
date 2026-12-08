This is made on adding settings menu, so there won't be every ui included yet

# Settings Menu

For now settings menu is in seperate canvas layers. That is for convenience of using diffrent menus (for example going into settings menu from pause menu).

How getting into settings menu works for now:
1. Use `open_settings()` function inside SettingsMenu Node. (For now its used in PauseMenu for settings button)
2. Function will use show() on SettingsMenu and hide() on every other node in `UI` CanvasLayer, so every other ui is hidden while player is in settings menu.
3. `close_settings()` function will use hide() on SettingsMenu and show() on every other node in `UI` CanvasLayer.

Usage of settings menu:
1. After getting into settings there are four categories. To add setting to a category you need to add one of three settings components:
	- `check_box` button to change a bool value
	- `slider` slider changing int value
	- `value_box` box to enter int value
These settings components are supposed to go to:
	`SettingsMenu` Root node of `settings.tscn`
		`HBoxContainer`
			`CategoriesExpand`
				Category you have choosen
Every component have a signal `value_change()` that activates when player changes value of setting and it gives that value as `v`.
Also every component have their own values to change in inspector:
	- `Setting Name` changes name of setting that will be shown in game
	- `Value` value that setting have by deffault when launching game
	- `Min Value` minimum value that setting can have (slider and value_box)
	- `Max Value` maximum value that setting can have (slider and value_box)
	- `Step` by how much value in setting changes (slider and value_box)
Those components are located in:
	`code`
		`ui`
			`settings`
				folder of component you want

2. If you want to add functionality to setting you are supposed to link `value_change()` signal to category that setting is located in. 
If category doesn't have script, attach one and place it in:
	`code`
		`ui`
			`settings`
				`categories`

# Pause Menu

For now pause menu is simple 3 button menu that show after clicking `esc` button
