This is made on adding settings menu, so there won't be every ui included yet

# Settings Menu

Signals for menus managment:
	- `exit_settings_button_pressed()` its inside `SettingsMenu` node in `settings.tscn`. It will activate after pressing `EXIT` button in settings menu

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
