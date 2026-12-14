extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	var g = load("res://scenes/main.tscn").instantiate()
	g.save_path = "user://test_campaign.cfg"
	DirAccess.remove_absolute(g.save_path)
	root.add_child(g)
	g.difficulty=0
	assert(g.voices.size()==9)
	for voice in g.voices.values():
		var bytes=voice.stream.data
		var peak=0
		for offset in range(0,bytes.size(),2):
			peak=maxi(peak,absi(bytes.decode_s16(offset)))
		assert(peak>0 and peak<32767)
	g.effects=0
	g.ambience=0
	g.update_mix()
	assert(g.audio.volume_db < -70 and g.foot.volume_db < -70)
	g.effects=75
	g.ambience=75
	g.update_mix()
	assert(g.audio.volume_db > -4 and g.foot.volume_db > -4)
	print("PASS cue PCM and mix")
	var key = InputEventKey.new()
	key.pressed = true
	for code in [KEY_DOWN, KEY_ENTER, KEY_ENTER, KEY_ENTER, KEY_ESCAPE, KEY_ENTER, KEY_ENTER]:
		key.keycode = code
		g._input(key)
	assert(g.phase == "RUN")
	key.keycode = KEY_P
	g._input(key)
	assert(g.phase == "PAUSED")
	key.keycode = KEY_ENTER
	g._input(key)
	assert(g.phase == "RUN")
	g.reset_run()
	var start = g.player
	g.phase = "RUN"
	g.step(Vector2i.UP)
	assert(g.player == start)
	g.player = g.gate + Vector2i.DOWN
	g.step(Vector2i.UP)
	assert(g.player != g.gate)
	g.reset_run()
	g.phase = "RUN"
	var moves = 0
	g.dark = true
	var pos = g.ORIGIN + Vector2(54, 54)
	assert(g.Lab.reach(g, pos, Vector2.UP) < 23)
	assert(g.Lab.reach(g, pos, Vector2.RIGHT) > 145)
	for mode in [true, false]:
		g.follow = mode
		g.motion = mode
		g.queue_redraw()
		await process_frame
	g.player = Vector2i(23, 1)
	g.switch_power()
	assert(g.power == "" and g.blocked(Vector2i(24, 1)))
	g.reset_run()
	g.phase = "RUN"
	g.remaining = 3
	g.step(Vector2i.RIGHT)
	assert(g.travel > .2)
	g.reset_run()
	g.phase = "RUN"
	for index in 5:
		assert(g.stage == index)
		assert(g.phase == "RUN")
		moves = 0
		for goal in g.cards.duplicate() + g.PANELS.keys() + [g.gate]:
			var pending = [g.player]
			var paths = {g.player: []}
			while pending.size():
				var p = pending.pop_front()
				for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					var n = p + d
					if g.blocked(n) or paths.has(n) or (n == g.gate and goal != n):
						continue
					paths[n] = paths[p] + [d]
					pending.append(n)
			print(goal, paths.size())
			assert(paths.has(goal))
			for d in paths[goal]:
				g._process(maxf(g.travel, .16) + .02)
				g.step(d)
				moves += 1
			assert(g.player == goal)
			if g.PANELS.has(goal):
				key.keycode = KEY_E
				g._input(key)
				assert(g.power == g.PANELS[goal])
				await process_frame
		assert(g.blocked(Vector2i(24, 1)) and not g.blocked(Vector2i(33, 9)))
		assert(g.phase == "ESCAPED")
		print(g.remaining)
		var check = load("res://scenes/main.tscn").instantiate()
		check.save_path = g.save_path
		check.restore()
		assert(check.unlocked == mini(index + 1, 4) and check.best[index] > 0)
		check.audio.free()
		check.foot.free()
		check.free()
		print("PASS level ", index + 1, " moves ", moves)
		key.keycode = KEY_ENTER
		g._input(key)
		if index < 4:
			assert(g.phase == "BRIEF")
			await process_frame
			g._input(key)
	assert(g.page == "LEVELS")
	g._input(key)
	assert(g.stage == 0)
	DirAccess.remove_absolute(g.save_path)
	g.reset_run()
	assert(g.cards.size() == 3 and g.player == start)
	g.phase = "PAUSED"
	g._process(91)
	assert(g.remaining == 90)
	g.phase = "RUN"
	g._process(91)
	assert(g.phase == "TIME UP")
	print("PASS ", moves)
	g.free()
	await process_frame
	quit()
