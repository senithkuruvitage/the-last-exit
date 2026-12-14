extends RefCounted


static func paint(g, title, items, selected, t):
	var mint = g.FX.LAMP[g.stage]
	var v = Vector2(720, 320)
	g.box(Vector2.ZERO, 1000, 680, g.INK)
	# Perspective ribs, wet floor and the emergency lift.
	for i in range(12, 0, -1):
		var w = 65 * pow(1.24, i)
		var h = w * 1.26
		var p = v - Vector2(w, h)
		var tint = Color("112e3d").lerp(Color("286073"), float(12 - i) / 16)
		g.box(p, 2 * w, 2 * h, tint)
		g.box(p + Vector2(6, 8), 2 * w - 12, 2 * h - 12, Color("0a1a27"))
		g.box(v + Vector2(-0.35 * w, -h + 10), w * .7, 4, mint.darkened(0.4))
		for side in [-1, 1]:
			g.box(
				v + Vector2(side * (w - 13) - 2, -h * .6),
				4,
				h * .48,
				Color("eb6848") if i % 3 == 0 else tint
			)
	for side in [-1,1]:
		for i in 4:
			var x=side*(80+i*26)
			g.draw_line(v+Vector2(x,100),v+Vector2(x*3,360),Color("31515d"),2)
		for k in 3:
			var wire=PackedVector2Array()
			for j in 33:
				var f=j/32.0
				wire.append(Vector2(720+side*(65+226*f),197-194*f+sin(PI*f)*(55+k*12)))
			g.draw_polyline(wire,Color("020a11"),3+k)
		g.FX.bloom(g,v+Vector2(side*80,-52),Color("ff5527"),76,1+.35*sin(t*2))
		g.box(v+Vector2(side*80-3,-65),6,26,Color("ff7652"))
	g.box(v - Vector2(56, 81), 112, 174, Color("102532"))
	g.box(v - Vector2(1, 80), 2, 172, g.INK)
	g.box(v - Vector2(34, 102), 68, 20, Color("ff6844"))
	g.label("EXIT", 686, 233, 14, g.INK, 68)
	for side in [-1,1]:
		g.box(v+Vector2(side*28-15,-56),30,44,g.INK)
		g.box(v+Vector2(side*28-13,-54),26,38,Color("1d4853"))
		for j in 5:
			var p=v+Vector2(side*(8+j*9),70)
			g.draw_line(p,p+Vector2(side*6,-8),Color("d8994d"),4)
	g.FX.bloom(g,v-Vector2(0,92),Color("ff754a"),85,.65)
	for i in 55:
		var y = i * 4.8
		var width = 10 + fmod(i * 47, 65) + sin(t * 2 + i) * 8
		g.box(Vector2(720 - width / 2, 416 + y), width, 2, Color(1, .35, .18, .26 * (1 - y / 280)))
	for i in 75:
		g.box(
			Vector2(435 + fmod(i * 139 + t * 5, 560), fmod(i * 71 + 680 - t * 7, 680)),
			2,
			2,
			Color(.6, 1, 1, .32)
		)
	g.box(Vector2.ZERO, 429, 680, g.INK)
	for i in 100:
		g.box(Vector2(429 + i * 2, 0), 2, 680, Color(.027, .071, .118, 1 - i * .01))
	g.label(
		"SUBLEVEL   %02d     /     %s" % [g.stage + 1, g.NAMES[g.stage].to_upper()],
		64,
		85,
		13,
		mint
	)
	g.label("THE LAST", 60, 162, 57)
	g.label("EXIT", 57, 250, 100, mint)
	for j in 3:
		var p=Vector2(302+j*19,224)
		g.draw_line(p,p+Vector2(13,-23),Color(mint,.3+j*.32),7)
	g.label(title, 64, 303, 15, Color("9fbacc"))
	for i in items.size():
		var y = 322 + i * 48
		var active = selected == i
		g.box(Vector2(64, y), 325, 41, mint if active else Color("102333"))
		g.label(items[i], 82, y + 27, 16, g.INK if active else Color.WHITE)
	g.label("W / S    SELECT       ENTER    CONFIRM", 64, 637, 13, Color("95b3c6"))
	g.label("V 0.9", 912, 637, 13, mint)
