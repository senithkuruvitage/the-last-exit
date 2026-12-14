extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	var key=InputEventKey.new()
	key.pressed=true
	for stage in 5:
		for difficulty in 3:
			g.brief(stage)
			g.difficulty=posmod(difficulty-1,3)
			key.keycode=KEY_RIGHT
			g._input(key)
			assert(g.difficulty==difficulty)
			var f=g.fauna
			assert(f.creatures.size()==difficulty*2)
			key.keycode=KEY_ENTER
			g._input(key)
			assert(g.phase=="RUN")
			key.keycode=KEY_C
			for i in 3:
				g._input(key)
				assert(g.follow==(i!=2) and g.close_view==(i==1))
				await process_frame
			await process_frame
			for i in 200:
				f.tick(g,.05)
				for c in f.creatures:
					var cell=Vector2i(f.position_of(c).round())
					assert(g.MAP[cell.y][cell.x]==".")
			if difficulty==0: continue
			var first=f.creatures[0]
			first.pos=1.0
			g.player=Vector2i(f.position_of(first))
			f.tick(g,.01)
			assert(first.alert and f.hp==2)
			assert(f.danger())
			await process_frame
			f.contact(g)
			assert(f.hp==2)
			for j in 2:
				f.shield=0
				f.contact(g)
			assert(g.phase=="CAUGHT" and f.hp==0)
			key.keycode=KEY_R
			g._input(key)
			assert(g.phase=="RUN" and f.hp==3)
		print("PASS patrols ",stage+1)
	g.free()
	await process_frame
	quit()
