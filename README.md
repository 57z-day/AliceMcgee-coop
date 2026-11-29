[size=5][b]Alice Co-op — 2-Player Cooperative Mode for American McGee's Alice[/b][/size]

Play the whole of American McGee's Alice with a friend in real-time co-op over LAN (or VPN). One player hosts, the other joins as a second Alice, in the spirit of "Seamless Co-op" mods.

[size=4][b]Features[/b][/size]
[list]
[*]2-player co-op (host + client) over LAN or VPN
[*]Save and load your game with both players (normally blocked in multiplayer)
[*]Shared progress: when one Alice gets the Vorpal Blade, the other gets it too; inventory carries over between levels
[*]No instant "mission failed" while the other Alice is still alive
[*]Revive system: hold the action key near your partner's body to revive her, sharing part of your health
[*]Player 2 uses a different dress color, so you can tell the two Alices apart
[*]Bring Player 2 to Player 1 at any time: [b]F9[/b] or hold [b]L3[/b] on a controller (host)
[*]Friendly fire toggle: [b]F10[/b] (off by default)
[*]Anti-stuck: if both Alices get stuck inside each other, Player 2 is moved to her last free spot
[*]Compatible with [b]Overkill mod (all credits for their creators)[/b] (its decorations appear for both players)
[*]Graphical launcher: Host / Join, remembers the host IP, shows your local IP, edits the config, creates a desktop shortcut (a .bat launcher is included as backup)
[*]Every option can be changed in [b]alice-coop.ini[/b] without recompiling
[/list]

[size=4][b]Requirements[/b][/size]
[list]
[*]American McGee's Alice for PC — tested with [the version included with Alice: Madness Returns]
[*]Windows O.S
[*][b]Both players need the mod installed[/b]
[*]Two PCs (the game cannot run twice on the same PC)
[/list]

[size=4][b]Installation[/b][/size]
[list=1]
[*]Extract the archive into the game's [b]bin[/b] folder (where alice.exe is)
[*]If you use VorpalFix: open VorpalFix.ini and set [b]DisableWinsockInitialization = 0[/b]
[*]Run [b]Crear-Acceso-Directo.bat[/b] to create a desktop shortcut, or open [b]Alice-Coop.bat[/b]
[*]Host: choose "Host", start a new game or load a save, and give your IP to the other player
[*]Client: choose "Join" and type the host's IP
[*]If the client can't connect, allow alice.exe through Windows Firewall on the host
[/list]

[size=4][b]Uninstall[/b][/size]
Delete xinput1_3.dll, alice-coop.ini and the launcher files from the bin folder.

[size=4][b]Known issues[/b][/size]
[list]
[*]Only 2 players
[*]Playing over Wi-Fi can add noticeable lag; wired Ethernet is recommended
[*]Some visual glitches may occur with VorpalFix/ReShade
[*]This is an early release — please report bugs in the Bugs tab and include the alice-coop_<number>.log file from the bin folder
[/list]

[size=4][b]How it works / Antivirus note[/b][/size]
The mod is a proxy DLL (xinput1_3.dll) that the game loads at startup. It forwards the real XInput functions to Windows and patches the game in memory (alice.exe and fgamex86.dll) to make co-op work. It does not modify any game files on disk, does not download anything and only connects to the other player through the game's own network code. Some antivirus programs flag proxy DLLs as suspicious; this is a false positive. The full source code is public so anyone can check and build it.

[b]SHA-256 (xinput1_3.dll v0.38):[/b] 4732D6FF84E7FA4B554FF907C88B56658D2C57DAF8B66C806074E82F905F84F2

[size=4][b]Credits[/b][/size]
[list]
[*][Overkill — all their author mod] for the Overkill mod
[*][VorpalFix — all their author mod]
this two is only decoration and HD bunddle it's not obligatory
[*]American McGee's Alice © Electronic Arts. This is a fan-made, non-commercial mod.
[/list]
