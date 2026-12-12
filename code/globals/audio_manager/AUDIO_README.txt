To anyone who needs to use the audio manager: 
	
	the structure is AudioManager.func(AudioManager.Sounds.sound_name)
	
	EXCEPT for stop because it's usually wanted to stop the current player:
		
		AudioManager.stop(AudioManager._current_music)
	
did it this way to autocomplete names

The characters' themes are their names and their sfx, sfx_name
