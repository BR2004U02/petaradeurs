--[[
	XSF, Xypher's Shooter Framework
	Docs, downloads and updates: https://xsfshooter.com
	Support: join the XSF Discord at https://discord.gg/W8mWeGqMeJ or email support@xsfshooter.com

	Where things go
	  ReplicatedStorage.XSF                    this folder
	  ServerScriptService.XSF                  server code
	  StarterPlayer.StarterPlayerScripts.XSF_Boot
	  ServerStorage.XSF_Tools                  optional, the ACS importer (Studio only)

	Setting it up
	  The easy way is your dashboard at https://xsfshooter.com/dashboard:
	  game style, weapons and every common setting, no code. Servers pick it up
	  when they start.
	  You can also open GameConfig in this folder. Anything you change there
	  beats the website for that setting. Anything you don't write uses the
	  default from Shared.Defaults, which lists every option.
	  Preset = "Name" in GameConfig picks a named preset from your dashboard.

	Scripting
	  Server: require(game.ServerScriptService.XSF.Server)
	  Client: require(game.ReplicatedStorage.XSF.Client.API)

	In Studio, F3 shows a performance overlay and F4 opens a tuning panel for
	the gun in your hands.

]]

return nil
