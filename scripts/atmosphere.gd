extends RefCounted

const STEEL=[Color("305569"),Color("21615c"),Color("456488"),Color("694340"),Color("504875")]
const LAMP=[Color("68f7e0"),Color("9bed89"),Color("a6e6ff"),Color("ffb658"),Color("e2b6ff")]

static func bloom(g,p,c,r,energy):
 for i in range(5,0,-1):
  g.draw_circle(p,r*i*.2,Color(c,energy*(6-i)*.018))

static func vapor(g,t):
 for i in 8:
  var p=Vector2(118+fposmod(i*263+t*13,1020),170+fmod(127*i,475)+sin(i+t*.55)*23)
  g.draw_set_transform(p,0,Vector2(2.9,.63))
  bloom(g,Vector2.ZERO,LAMP[g.stage],80,.15)
 g.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

static func panel(g,p,x,y,id,t):
 var hue=LAMP[g.stage]
 if id==3 or id==17:
  for i in 4:
   var start=p+Vector2(5+i*7,22)
   g.draw_line(start,start+Vector2(4,-6),Color("eca544"),3)
 if id==2:
  g.box(p+Vector2(7,8),22,15,g.INK)
  for j in 4:
   var h=3+abs(sin(j+t*2+x))*7
   g.box(p+Vector2(10+j*5,21-h),2,h,hue)
 if id%6==1:
  var c=Color("ff6248") if x%2 else hue
  var lamp=p+Vector2(18,28)
  bloom(g,lamp,c,23,.8+.35*sin(t*3+x+y))
  g.box(lamp-Vector2(8,1),16,3,c)
  g.box(lamp-Vector2(5,0),10,1,Color.WHITE)
 if id==15 and g.motion:
  var age=fposmod(t+x*2.7+y,5)
  if age<.46:
   for k in 5:
    var v=Vector2(cos(k*4)*36,30+k*8)
    var tip=p+Vector2(16,14)+age*v
    g.draw_line(tip,tip-v*.07,Color(1,.75,.35,1-age*2),1.5)

static func water(g,p,x,y,height,t):
 g.box(p+Vector2(0,height),36,36-height,Color("1178bd99"))
 for j in 3:
  var wave=t*2.6+x*1.7+y*.7+j*2
  var row=8+j*10+sin(wave)*2
  if row>height:
   g.box(p+Vector2(8+7*cos(wave),row),10+4*sin(wave),1.5,Color("83e5ff99"))
 if height>0:
  for j in 6:
   var crest=height+sin(x*6+j+t*3)*1.4
   g.box(p+Vector2(6*j,maxf(0,crest)),6,2,Color("9deaff"))
