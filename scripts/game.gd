extends Node2D

const TILE = 36
const ORIGIN = Vector2(50, 88)
var LIMIT = 90.0
const AQUA = Color("49f2cc")
const GOLD = Color("ffbe52")
const INK = Color("07121e")
var MAP = preload("res://levels/station.gd").MAP
const FLOORS = [
	preload("res://levels/station.gd").MAP,
	preload("res://levels/sector1.gd").MAP,
	preload("res://levels/sector2.gd").MAP,
	preload("res://levels/sector3.gd").MAP,
	preload("res://levels/sector4.gd").MAP
]
const NAMES = ["Relay Station", "Pump Hall", "Cold Storage", "Turbine Deck", "Surface Lift"]
const LOGS = [
	"A burst pipe has sealed the station. The last lift is five floors above you.",
	"The pumps have failed. Water is pouring up through the floor grates.",
	"The cold room is thawing. A radio crackles behind the sealed bulkhead.",
	"A voice breaks through the static. The rescue crew is waiting above.",
	"Daylight cuts through the shaft. One last transfer will start the lift."
]
var stage = 0
var unlocked = 0
var best = [0.0, 0.0, 0.0, 0.0, 0.0]
var save_path = "user://campaign.cfg"
var save_ok = true


func restore():
	var data = ConfigFile.new()
	if data.load(save_path) != OK:
		return
	unlocked = clampi(int(data.get_value("progress", "level", 0)), 0, 4)
	for i in 5:
		best[i] = float(data.get_value("times", str(i), 0.0))


func finish():
	var elapsed = LIMIT - remaining
	if best[stage] == 0 or elapsed < best[stage]:
		best[stage] = elapsed
	unlocked = maxi(unlocked, mini(4, stage + 1))
	var data = ConfigFile.new()
	data.set_value("progress", "level", unlocked)
	for i in 5:
		data.set_value("times", str(i), best[i])
	save_ok = data.save(save_path) == OK


func brief(index):
	stage = index
	MAP = FLOORS[index]
	LIMIT = 90.0 - 5 * index
	reset_run()
	cursor = 0
	page = "MAIN"
	phase = "BRIEF"
	queue_redraw()


const Menu = preload("res://scripts/menu.gd")
var page = "MAIN"
var cursor = 0
var clock = 0.0
var dark = true
const Cues=preload("res://scripts/cues.gd")
var voices={}
var effects=75
var ambience=75
var ring=0.0
var ring_color=Color.WHITE
var ring_cell=Vector2i.ZERO
var deny_delay=0.0

func cue(id):
	if effects>0 and DisplayServer.get_name()!="headless":
		voices[id].play()

func pulse(tint):
	ring_color=tint
	ring_cell=player
	ring=.52

func update_mix():
	audio.volume_db=linear_to_db(maxf(.0001,ambience/100.0))
	audio.stream_paused=ambience==0
	foot.volume_db=linear_to_db(maxf(.0001,effects/100.0))
	for voice in voices.values():
		voice.volume_db=foot.volume_db
		if effects==0: voice.stop()

const FX=preload("res://scripts/atmosphere.gd")
var motion = true
var fauna=preload("res://scripts/fauna.gd").new()
var difficulty=1
var audio = AudioStreamPlayer.new()
var config = ConfigFile.new()
const Lab = preload("res://scripts/lab.gd")
var power = ""
const WORLD = Vector2(1260, 756)
const PANELS = {Vector2i(23, 1): "A", Vector2i(31, 11): "B"}
const DOORS = {Vector2i(24, 1): "A", Vector2i(33, 9): "B"}
var facing = Vector2.RIGHT
var origin_cell = Vector2i.ZERO
var travel = 0.15
var foot = AudioStreamPlayer.new()
var stamina = 1.0
var follow = false
var close_view=false
var pending = Vector2i.ZERO
var parity = 1
var exhausted = false

var player: Vector2i
var gate: Vector2i
var cards: Array[Vector2i] = []
var phase = "READY"
var remaining = LIMIT
var cooldown = 0.0
var notice = ""
var duration = 0.0


func _ready():
	restore()
	reset_run()
	config.load("user://exit02.cfg")
	dark = config.get_value("options", "dark", true)
	motion = config.get_value("options", "motion", true)
	ambience=config.get_value("options","ambience",75)
	effects=config.get_value("options","effects",75)
	for id in Cues.NOTES:
		var voice=AudioStreamPlayer.new()
		voice.stream=Cues.build(id)
		voices[id]=voice
		add_child(voice)
	var sound = AudioStreamWAV.load_from_file("res://audio/drift.wav")
	add_child(audio)
	if sound:
		sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sound.loop_end = sound.get_length() * sound.mix_rate
		audio.stream = sound
		if DisplayServer.get_name() != "headless":
			audio.play()
	add_child(foot)
	var sample = AudioStreamWAV.new()
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	sample.mix_rate = 22050
	var data = PackedByteArray()
	data.resize(4400)
	var rng = RandomNumberGenerator.new()
	rng.seed = 32
	for i in 2200:
		var t = i / 22050.0
		data.encode_s16(
			i * 2, int((sin(590 * t) * 4500 + rng.randf_range(-1900, 1900)) * exp(-52 * t))
		)
	sample.data = data
	foot.stream = sample
	update_mix()


func reset_run():
	cards.clear()
	power = ""
	for y in MAP.size():
		for x in MAP[y].length():
			var cell = Vector2i(x, y)
			match MAP[y][x]:
				"S":
					player = cell
				"C":
					cards.append(cell)
				"E":
					gate = cell
	remaining = LIMIT
	cooldown = 0
	origin_cell = player
	facing = Vector2.RIGHT
	pending = Vector2i.ZERO
	stamina = 1.0
	exhausted = false
	duration = 0
	ring=0
	deny_delay=0
	fauna.spawn(self,difficulty)
	phase = "READY"
	queue_redraw()


func options():
	if page == "LEVELS":
		var rows = []
		for i in 5:
			var tag = "Locked" if i > unlocked else ("%.1fs" % best[i] if best[i] > 0 else "Play")
			rows.append("%02d   %s    /    %s" % [i + 1, NAMES[i], tag])
		rows.append("Back")
		return rows
	if page == "OPTIONS":
		return [
			"Visibility    /    " + ("Flashlight" if dark else "Full map"),
			"Ambience    /    %d%%"%ambience,
			"Sound effects    /    %d%%"%effects,
			"Ambient motion    /    " + ("On" if motion else "Off"),
			"Back"
		]
	if page == "CREDITS":
		return ["Back"]
	var list = ["New Game", "Settings", "Level Select", "Credits", "Quit"]
	if unlocked > 0 and phase == "READY":
		list.push_front("Continue Campaign")
	if phase == "PAUSED":
		list.push_front("Continue")
	return list


func activate():
	var choice = options()[cursor]
	if page == "LEVELS" and cursor < 5:
		if cursor <= unlocked:
			brief(cursor)
		return
	if page == "OPTIONS" and cursor < 4:
		match cursor:
			0:
				dark = not dark
			1:
				ambience=(ambience+25)%125
				update_mix()
			2:
				effects=(effects+25)%125
				update_mix()
				cue("pickup")
			3:
				motion = not motion
		config.set_value("options", "dark", dark)
		config.set_value("options", "motion", motion)
		config.set_value("options","ambience",ambience)
		config.set_value("options","effects",effects)
		config.save("user://exit02.cfg")
		return
	match choice:
		"New Game":
			brief(0)
		"Continue Campaign":
			brief(unlocked)
		"Level Select":
			page = "LEVELS"
		"Continue":
			phase = "RUN"
		"Settings":
			page = "OPTIONS"
		"Credits":
			page = "CREDITS"
		"Back":
			page = "MAIN"
		"Quit":
			get_tree().quit()
	cursor = 0


func _input(event):
	if phase == "BRIEF":
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
				difficulty=posmod(difficulty+(-1 if event.keycode in [KEY_LEFT,KEY_A] else 1),3)
				fauna.spawn(self,difficulty)
			elif event.keycode == KEY_ESCAPE:
				phase = "READY"
			elif event.keycode in [KEY_SPACE, KEY_ENTER]:
				phase = "RUN"
		elif (
			event is InputEventMouseButton
			and event.pressed
			and event.button_index == MOUSE_BUTTON_LEFT
		):
			for i in 3:
				if Rect2(90+i*158,482,147,40).has_point(event.position):
					difficulty=i
					fauna.spawn(self,difficulty)
			if Rect2(90,576,360,52).has_point(event.position): phase="RUN"
		queue_redraw()
		return
	if (
		phase == "ESCAPED"
		and event is InputEventKey
		and event.pressed
		and not event.echo
		and event.keycode in [KEY_ENTER, KEY_SPACE]
	):
		if stage < 4:
			brief(stage + 1)
		else:
			phase = "READY"
			cursor = 0
			page = "LEVELS"
		queue_redraw()
		return
	if phase in ["READY", "PAUSED"]:
		if (
			event is InputEventMouseMotion
			or (
				event is InputEventMouseButton
				and event.pressed
				and event.button_index == MOUSE_BUTTON_LEFT
			)
		):
			for i in options().size():
				if Rect2(64, 322 + i * 48, 325, 41).has_point(event.position):
					cursor = i
					if event is InputEventMouseButton:
						activate()
					break
		elif event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_W, KEY_UP:
					cursor = posmod(cursor - 1, options().size())
				KEY_S, KEY_DOWN:
					cursor = (cursor + 1) % options().size()
				KEY_ENTER, KEY_SPACE:
					activate()
				KEY_ESCAPE, KEY_P:
					if page != "MAIN":
						page = "MAIN"
					elif phase == "PAUSED":
						phase = "RUN"
					cursor = 0
		queue_redraw()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E and phase == "RUN":
			switch_power()
		elif event.keycode == KEY_C:
			if not follow: follow=true
			elif not close_view: close_view=true
			else:
				close_view=false
				follow=false
		elif event.keycode == KEY_R or (phase != "RUN" and event.keycode in [KEY_SPACE, KEY_ENTER]):
			reset_run()
			phase = "RUN"
		elif event.keycode in [KEY_ESCAPE, KEY_P]:
			phase = "PAUSED" if phase == "RUN" else "READY"
			cursor = 0
		elif (
			phase == "RUN"
			and event.keycode in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]
		):
			var direction = held()
			if direction != Vector2i.ZERO:
				if cooldown <= 0:
					step(direction)
				else:
					pending = direction
		queue_redraw()


func held() -> Vector2i:
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		return Vector2i.LEFT
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		return Vector2i.RIGHT
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		return Vector2i.UP
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		return Vector2i.DOWN
	return Vector2i.ZERO


func _process(delta):
	if phase in ["READY", "PAUSED"] and motion:
		clock = fmod(clock + delta, 90.0)
		queue_redraw()
	if phase != "RUN":
		return
	deny_delay-=delta
	ring=maxf(0,ring-delta)
	var before=ceili(remaining)
	remaining = maxf(0, remaining - delta)
	var now=ceili(remaining)
	if before!=now and now in [10,5,4,3,2,1]: cue("warning")
	cooldown -= delta
	if cooldown <= 0 or travel > .12:
		stamina = minf(1, stamina + delta * .22)
	if stamina > .3:
		exhausted = false
	duration -= delta
	if remaining <= 0:
		phase = "TIME UP"
		cue("lost")
	elif phase=="RUN" and cooldown <= 0 and pending != Vector2i.ZERO:
		step(pending)
		pending = Vector2i.ZERO
	elif cooldown <= 0 and held() != Vector2i.ZERO:
		step(held())
	if phase=="RUN": fauna.tick(self,delta)
	queue_redraw()


func blocked(cell: Vector2i) -> bool:
	return MAP[cell.y][cell.x] == "#" or (DOORS.has(cell) and DOORS[cell] != power)


func switch_power():
	duration = 2
	if not PANELS.has(player):
		notice = "Stand on a round relay"
		return
	if not cards.is_empty():
		cue("denied")
		notice = "Relay needs all 3 cards"
		return
	power = PANELS[player]
	cue(power)
	pulse(AQUA)
	notice = "Power routed to door " + power


func flood_line():
	return 20.0 * remaining / LIMIT


func objective():
	if cards.is_empty() and PANELS.has(player) and power != PANELS[player]:
		return "E   /   Power door " + PANELS[player]
	if not cards.is_empty():
		return "1 card left" if cards.size()==1 else "%d cards left"%cards.size()
	if power == "":
		return "Activate A at the east passage"
	if power == "A":
		return "Find relay B in the east wing"
	return "Reach EXIT in the northeast"


func step(direction: Vector2i):
	facing = Vector2(direction)
	var target = player + direction
	if blocked(target):
		if DOORS.has(target):
			if deny_delay<=0:
				cue("denied")
				deny_delay=1.0
			notice = "Use relay " + DOORS[target] + " with E"
			duration = 1.5
		return
	if target == gate and not cards.is_empty():
		notice = "LOCKED   /   Find all cards"
		duration = 1.6
		return
	origin_cell = player
	var sprint = Input.is_key_pressed(KEY_SHIFT) and not exhausted
	travel = .095 if sprint else .155
	if target.y + .5 >= flood_line():
		travel *= 1.55
	cooldown = travel
	if sprint:
		stamina = maxf(0, stamina - .033)
		if stamina <= 0:
			exhausted = true
	parity *= -1
	if target.y+.5>=flood_line():
		cue("splash")
	elif effects>0 and DisplayServer.get_name() != "headless":
		foot.pitch_scale = 1.1 if parity > 0 else .94
		foot.play()
	player = target
	fauna.contact(self)
	if phase=="CAUGHT": return
	if cards.has(player):
		cards.erase(player)
		cue("complete" if cards.is_empty() else "pickup")
		pulse(GOLD)
		notice = "Find relay A in the northeast" if cards.is_empty() else "Card collected   /   "+objective()
		duration = 1.5
	if player == gate:
		phase = "ESCAPED"
		cue("escape")
		finish()


func box(p: Vector2, w, h, c):
	draw_rect(Rect2(p, Vector2(w, h)), c)


func label(s, x, y, size, c = Color.WHITE, width = -1):
	draw_string(
		ThemeDB.fallback_font,
		Vector2(x, y),
		s,
		HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT,
		width,
		size,
		c
	)


func _draw():
	if phase == "BRIEF":
		box(Vector2.ZERO, 1000, 680, INK)
		box(Vector2(90, 114), 820, 3, AQUA)
		label("EVACUATION LOG    /    %02d OF 05" % [stage + 1], 90, 165, 16, AQUA)
		label(NAMES[stage].to_upper(), 88, 245, 54)
		label(LOGS[stage], 90, 300, 19, Color("b6cfdd"))
		label("01    Collect three gold cards before the water slows you down.", 90, 375, 19, GOLD)
		label("02    Stand on A and press E. Cross the door, then do the same at B.", 90, 415, 19)
		label("03    Reach the northeast exit within %d seconds." % int(LIMIT), 90, 455, 19)
		for i in 3:
			box(Vector2(90+i*158,482),147,40,AQUA if i==difficulty else Color("233b51"))
			label(fauna.MODES[i],90+i*158,508,17,INK if i==difficulty else Color.WHITE,147)
		label("A / D    Choose difficulty",595,508,15)
		label("No creatures" if difficulty==0 else "%d creatures   /   3 HP   /   Leave their lane when they turn red."%fauna.creatures.size(),90,553,17,GOLD)
		box(Vector2(90, 576), 360, 52, AQUA)
		label("ENTER   /   START LEVEL", 90, 609, 18, INK, 360)
		label("ESC    Main menu", 704, 609, 16)
		return
	if phase in ["READY", "PAUSED"]:
		var title = "PAUSED" if phase == "PAUSED" else "5 FLOORS   /   ONE WAY OUT"
		if page == "LEVELS":
			title = "LEVEL SELECT   /   BEST TIMES"
		if page == "OPTIONS":
			title = "SETTINGS"
		if page == "CREDITS":
			title = "SENITH KURUVITAGE    /    GODOT 4"
		Menu.paint(self, title, options(), cursor, clock if motion else 0.0)
		return
	box(Vector2.ZERO, 1000, 680, INK)
	var progress = clampf(1.0 - cooldown / travel, 0, 1) if phase == "RUN" else 1.0
	var center = (
		ORIGIN + Vector2(origin_cell).lerp(Vector2(player), progress) * TILE + Vector2(18, 18)
	)
	var zoom = 2.15 if close_view else (1.35 if follow else 5.0 / 7.0)
	var offset = (Vector2(450, 270) - (center - ORIGIN) * zoom).clamp(
		(Vector2(900, 540) - WORLD * zoom).min(Vector2.ZERO), Vector2.ZERO
	)
	draw_set_transform(ORIGIN * (1 - zoom) + offset, 0, Vector2.ONE * zoom)
	for y in MAP.size():
		for x in MAP[y].length():
			var p = ORIGIN + Vector2(x, y) * TILE
			var screen = ORIGIN + offset + Vector2(x, y) * TILE * zoom
			if not Rect2(ORIGIN, Vector2(900, 540)).grow(55).has_point(screen):
				continue
			Lab.tile(self, p, x, y)
			if MAP[y][x] != "#" and y + 1 > flood_line():
				var level = clampf(flood_line() - y, 0, 1) * TILE
				FX.water(self,p,x,y,level,remaining if motion else 0.0)
	if dark:
		box(ORIGIN, WORLD.x, WORLD.y, Color("02091755"))
		Lab.torch(self, center, facing)
	var saved_transform=ORIGIN*(1-zoom)+offset
	FX.vapor(self,remaining if motion else 0.0)
	draw_set_transform(saved_transform,0,Vector2.ONE*zoom)
	for pos in PANELS:
		var p = ORIGIN + Vector2(pos) * TILE
		var code = PANELS[pos]
		var tint = AQUA if code == power else Color("c5acff")
		FX.bloom(self,p+Vector2(18,18),tint,28,1.0)
		draw_circle(p+Vector2(18,18),17,tint)
		label(code, p.x, p.y + 26, 22, INK, 36)
	for pos in DOORS:
		var p = ORIGIN + Vector2(pos) * TILE
		if blocked(pos):
			box(p, 36, 36, Color("ed624a"))
			label(DOORS[pos], p.x, p.y + 26, 22, INK, 36)
		else:
			box(p, 4, 36, AQUA)
			box(p + Vector2(32, 0), 4, 36, AQUA)
	var door = ORIGIN + Vector2(gate) * TILE
	var light = AQUA if cards.is_empty() else Color.SALMON
	box(door + Vector2(2, 1), 32, 34, light)
	box(door + Vector2(4, 6), 28, 29, INK)
	label("EXIT", door.x, door.y + 24, 11, light, 36)
	for card in cards:
		var p = ORIGIN + Vector2(card) * TILE
		FX.bloom(self,p+Vector2(18,18),GOLD,24,1.1+.35*sin(remaining*4) if motion else 1.0)
		box(p + Vector2(7, 10), 22, 16, GOLD)
		box(p + Vector2(7, 13), 22, 4, INK)
		box(p + Vector2(10, 20), 5, 3, INK)
	if player.y+.5>=flood_line() and motion:
		for i in 2:
			var r=fposmod(-remaining*1.7+i*.5,1)
			draw_arc(center,10+r*14,0,TAU,24,Color(.55,.94,1,.65*(1-r)),1.6)
	if ring>0 and motion:
		var source=ORIGIN+Vector2(ring_cell)*TILE+Vector2(18,18)
		var alpha=ring/.52
		draw_arc(source,14+34*(1-alpha),0,TAU,36,Color(ring_color,alpha),2.5)
		for k in 8:
			var ray=Vector2.RIGHT.rotated(k*TAU/8)
			var tip=source+ray*(20+36*(1-alpha))
			draw_line(tip,tip+ray*5,Color(ring_color,alpha),2)
	fauna.paint(self)
	if fauna.shield>0:
		draw_arc(center,16,0,TAU*fauna.shield/2.5,28,AQUA,2.5)
	Lab.explorer(self, center, facing, sin(progress * PI) * parity * 5)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	box(Vector2.ZERO, 1000, 88, INK)
	box(Vector2(0, 628), 1000, 52, INK)
	box(Vector2(0, 88), 50, 540, INK)
	box(Vector2(950, 88), 50, 540, INK)
	label(fauna.MODES[difficulty].to_upper(),332,24,11,AQUA)
	for i in 3: box(Vector2(397+22*i,15),18,9,Color.SALMON if i<fauna.hp else Color("35495e"))
	label("STAMINA", 332, 40, 12, AQUA)
	box(Vector2(332, 50), 130, 6, Color("304859"))
	box(Vector2(332, 50), 130 * stamina, 6, Color.SALMON if exhausted else AQUA)
	label("%02d   %s" % [stage + 1, NAMES[stage]], 50, 46, 23)
	label(
		(
			"FLOOD  %d%%     /     POWER  %s"
			% [int(100 * (1 - remaining / LIMIT)), power if power != "" else "OFF"]
		),
		51,
		69,
		12,
		AQUA
	)
	label("ACCESS   %d / 3" % (3 - cards.size()), 515, 52, 18, GOLD)
	label(
		"LOCKED" if cards.size() else "READY", 704, 52, 17, Color.SALMON if cards.size() else AQUA
	)
	var t = ceili(remaining)
	label("%02d:%02d" % [floori(t / 60.0), t % 60], 852, 54, 31, AQUA if t > 15 else Color.SALMON)
	box(Vector2(50, 79), 900 * remaining / LIMIT, 3, AQUA if t > 15 else Color.SALMON)
	label(
		"WASD  Move    Shift  Run    E  Relay    C  View    P  Pause    R  Retry",
		50,
		660,
		14,
		Color("b2ccda")
	)
	if remaining<=10 and phase=="RUN":
		var strength=.65+.25*sin(remaining*TAU) if motion else .8
		draw_rect(Rect2(ORIGIN,Vector2(900,540)),Color(1,.32,.23,strength),false,3.0)
		label("FINAL SECONDS",840,70,11,Color.SALMON)
	if fauna.danger() and phase=="RUN":
		box(Vector2(608,636),342,35,Color("722534"))
		label("SPOTTED    /    Turn into a side passage",608,659,15,Color.WHITE,342)
	else:
		label(notice if duration > 0 else objective(), 620, 660, 16, GOLD, 330)
	if phase != "RUN":
		box(ORIGIN, 900, 540, Color("020911aa"))
		box(Vector2(225, 252), 550, 190, INK)
		box(Vector2(225, 252), 550, 4, AQUA)
		label("RESCUED" if stage == 4 and phase == "ESCAPED" else phase, 225, 317, 36, AQUA, 550)
		var hint = "Collect all three cards and activate both relays."
		if phase == "ESCAPED":
			hint = (
				("Time %.1fs    /    Best %.1fs" % [LIMIT - remaining, best[stage]])
				if save_ok
				else "Could not save progress"
			)
		if phase=="CAUGHT": hint="Turn into a side passage to escape."
		if phase == "TIME UP":
			hint = "The station flooded. Try a different route."
		if phase == "PAUSED":
			hint = "The countdown is paused."
		label(hint, 225, 360, 18, Color.WHITE, 550)
		label(
			(
				("ENTER   /   LEVEL SELECT" if stage == 4 else "ENTER   /   NEXT LEVEL")
				if phase == "ESCAPED"
				else "ENTER   /   RETRY"
			),
			225,
			408,
			15,
			GOLD,
			550
		)


func _exit_tree():
	audio.stop()
