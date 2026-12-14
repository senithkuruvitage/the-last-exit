extends RefCounted

const MODES = ["Easy", "Normal", "Hard"]
var creatures = []
var hp = 3
var shield = 0.0
var time = 0.0
var mode = 1

func spawn(g, difficulty):
	mode = difficulty
	hp = 3
	shield = 0
	time = 0
	creatures.clear()
	if mode == 0: return
	# Choose long, separated runs of bare floor, away from mission items.
	var lanes = []
	for y in range(1,20):
		for x in range(1,34):
			for axis in [Vector2i.RIGHT, Vector2i.DOWN]:
				var a = Vector2i(x,y)
				var prev = a-axis
				if g.MAP[prev.y][prev.x]==".": continue
				var end = a
				while g.MAP[end.y][end.x]==".":
					end += axis
				var span = (end-a).length()-1
				if span>=3 and x+y>6: lanes.append([a,axis,span])
	lanes.sort_custom(func(a,b): return a[2]>b[2])
	var occupied = []
	for lane in lanes:
		var cells = []
		var valid = true
		for i in int(lane[2])+1:
			var cell = lane[0]+lane[1]*i
			if occupied.has(cell): valid=false
			cells.append(cell)
		if not valid: continue
		occupied.append_array(cells)
		var mid = lane[2]*.5
		creatures.append({"start":Vector2(lane[0]),"axis":Vector2(lane[1]),"length":lane[2],"pos":mid,"dir":1,"kind":creatures.size()%2,"alert":false})
		if creatures.size()>=mode*2: break

func position_of(c):
	return c.start+c.axis*c.pos

func contact(g):
	if shield>0 or g.phase!="RUN": return
	for c in creatures:
		if position_of(c).distance_to(Vector2(g.player))<.69:
			hp-=1
			shield=2.5
			g.notice="Hit   /   %d HP left"%hp
			g.duration=1.2
			g.pulse(Color.SALMON)
			g.cue("denied" if hp>0 else "lost")
			if hp<=0: g.phase="CAUGHT"
			return

func tick(g,delta):
	time+=delta
	shield=maxf(0,shield-delta)
	for c in creatures:
		var diff=Vector2(g.player)-c.start
		var along=diff.dot(c.axis)
		c.alert=abs(diff.cross(c.axis))<.1 and along>=0 and along<=c.length and abs(along-c.pos)<4
		if c.alert and abs(along-c.pos)>.1: c.dir=sign(along-c.pos)
		var speed=1.2+.35*mode
		if c.kind==1: speed*=.35+1.35*pow(sin(time*3),2)
		if c.alert: speed*=1.5
		c.pos=clampf(c.pos+c.dir*speed*delta,0,c.length)
		if c.pos<=0 or c.pos>=c.length: c.dir*=-1
	contact(g)

func danger():
	for c in creatures:
		if c.alert: return true
	return false

func paint(g):
	for c in creatures:
		var p=g.ORIGIN+position_of(c)*36+Vector2(18,18)
		var f=c.axis*c.dir
		var s=Vector2(-f.y,f.x)
		var t=time if g.motion else 0.0
		var glow=Color("ff5540") if c.alert else (Color("e794ff") if c.kind==0 else Color("b9ff63"))
		g.draw_circle(p+Vector2(1,3),15,Color("02060ace"))
		g.FX.bloom(g,p,glow,26,1.25)
		if c.kind==0:
			# A forked tail and a scalloped, translucent mantle.
			for d in [-1,1]:
				var last=p-f*5
				for i in range(1,9):
					var tip=p-f*(5+i*2.3)+s*d*(5+3*sin(t*6-i*.63))
					g.draw_line(last,tip,glow,3.1-.26*i)
					last=tip
				var wing=p+s*d*(16+1.8*sin(t*6))-f*4
				var spine=p+s*d*10-f*12
				var nose=p+f*13
				g.draw_colored_polygon(PackedVector2Array([nose,wing,spine,p-f*6]),glow.darkened(.28))
				g.draw_polyline(PackedVector2Array([nose,wing,spine]),glow,2)
				g.draw_line(p+f*4,spine,glow.lightened(.25),1.4)
			g.draw_circle(p,9,Color("381748"))
			g.draw_circle(p+f*2,6,glow)
			g.draw_circle(p+f*2,3.8,Color("170819"))
			g.draw_circle(p+f*3+s,1.6,Color.WHITE)
		else:
			# Six legs cycle in two alternating tripods.
			for d in [-1,1]:
				for j in range(-1,2):
					var swing=sin(t*10+j*PI)*d
					var knee=p+s*d*(11+swing)+f*(j*9+2)
					var toe=p+s*d*16+f*(j*11+4*swing-2)
					g.draw_polyline(PackedVector2Array([p+f*j*4,knee,toe]),glow,2.5)
					g.draw_circle(knee,2.2,glow.lightened(.32))
				g.draw_line(p+f*7+s*d*4,p+f*15+s*d*7,glow,2.4)
			for j in range(-2,2):
				var q=p+f*j*4
				g.draw_circle(q,7,glow.darkened(.2))
				g.draw_circle(q+f,5.4,Color("153131"))
				g.draw_line(q-f*2-s*4,q-f*2+s*4,glow,1.5)
			for d in [-1,1]: g.draw_circle(p+f*7+s*d*3,2,Color.WHITE)
		if c.alert:
			for j in 4:
				g.draw_arc(p,20+sin(t*8),j*PI/2+.2,j*PI/2+1.35,10,glow,2.5)
