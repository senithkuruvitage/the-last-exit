extends RefCounted


static func tile(g, p, x, y):
	var seed_id = (x * 17 + y * 31) % 23
	if g.MAP[y][x] == "#":
		g.box(p, 36, 36, Color("102331"))
		g.box(p + Vector2(1, 1), 34, 28, g.FX.STEEL[g.stage].lightened(.13))
		g.box(p + Vector2(1, 1), 34, 2, g.FX.STEEL[g.stage].lightened(.37))
		g.box(p + Vector2(3, 5), 30, 21, g.FX.STEEL[g.stage])
		for dx in [4, 30]:
			g.box(p + Vector2(dx, 6), 2, 2, Color("82a3ae"))
		if seed_id % 4 == 0:
			for j in 4:
				g.box(p + Vector2(9, 9 + j * 4), 18, 2, g.INK)
		elif seed_id % 5 == 0:
			for j in [12, 21]:
				g.box(p + Vector2(0, j), 36, 6, g.INK)
				g.box(p + Vector2(0, j + 1), 36, 2, Color("658591"))
				g.box(p + Vector2(9, j - 1), 4, 8, Color("456473"))
		g.FX.panel(g,p,x,y,seed_id,g.remaining if g.motion else 0.0)
	else:
		g.box(p, 36, 36, Color("0c1a28"))
		g.box(p + Vector2(1, 1), 34, 34, Color("142a37"))
		g.box(p + Vector2(4, 4), 28, 28, Color("112431"))
		if seed_id % 5 == 0:
			for i in 3:
				g.box(p + Vector2(6 + i * 4, 16 + i * 3), 14 - i * 3, 1, Color("325467"))
		if g.MAP[y - 1][x] == "#":
			g.box(p, 36, 5, Color("03091299"))


# March each light ray until it meets a solid tile.
static func reach(g, center, dir):
	for i in range(2, 231, 3):
		var cell = Vector2i((center + dir * i - g.ORIGIN) / g.TILE)
		if g.blocked(cell):
			return float(i)
	return 230.0


static func torch(g, center, forward):
	var last = Vector2.ZERO
	var previous = Color.WHITE
	for i in 65:
		var dir = forward.rotated((i - 32) * .017)
		var dist = reach(g, center, dir)
		var end = center + dir * dist
		var shade = Color(.75, 1, .92, .24 * (1.0 - dist / 230.0))
		if i > 0:
			g.draw_polygon(
				PackedVector2Array([center, last, end]),
				PackedColorArray([Color(.8, 1, .9, .43), previous, shade])
			)
		previous = shade
		last = end


static func explorer(g,p,facing,stride):
	# Local +X is forward. Boots and gloves move in opposite phases.
	var side=Vector2(-facing.y,facing.x)
	g.draw_circle(p+Vector2(1,3),15,Color("02071699"))
	for d in [-1,1]:
		var boot=p+side*5*d+facing*(stride*d-6)
		g.draw_line(boot-facing*3,boot+facing*5,g.INK,7)
		g.draw_line(boot,boot+facing*4,Color("728597"),4)
		var arm=p+side*10*d
		var hand=arm+facing*(6-stride*.45*d)
		g.draw_line(arm-facing*5,hand,Color("ff8835"),6)
		g.draw_circle(arm,3,Color("ffcb65"))
		g.draw_circle(hand,3,Color("202e39"))
	g.draw_circle(p,10,Color("be5827"))
	g.draw_line(p-facing*9-side*7,p-facing*9+side*7,g.INK,7)
	g.draw_line(p-facing*9-side*5,p-facing*9+side*5,Color("849bad"),4)
	g.draw_circle(p+facing,8.5,Color("fff0c3"))
	g.draw_line(p-facing*6,p+facing*2,Color("f28539"),3)
	g.draw_line(p+facing*5-side*7,p+facing*5+side*7,Color("082332"),6)
	g.draw_line(p+facing*5-side*5,p+facing*5+side*3,g.AQUA,2)
	var lamp=p+side*9+facing*9
	g.FX.bloom(g,lamp,g.AQUA,10,1.4)
	g.draw_circle(lamp,2.3,Color.WHITE)
