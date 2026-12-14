extends RefCounted

# Each cue uses a separate voice so footsteps cannot cut off a relay tone.
const NOTES = {
 "pickup": [523,784], "complete":[523,659,784,1047],
 "A":[220,330,440], "B":[330,494,659],
 "warning":[740], "denied":[160,125],
 "escape":[392,523,659,784,1047], "lost":[294,220,165,110],
 "splash":[96]
}

static func build(name):
 var sound=AudioStreamWAV.new()
 sound.format=AudioStreamWAV.FORMAT_16_BITS
 sound.mix_rate=22050
 var notes=NOTES[name]
 var length=0.16 if name in ["lost","escape"] else 0.082
 var samples=roundi(length*sound.mix_rate)
 var data=PackedByteArray()
 data.resize(2*samples*notes.size())
 var rng=RandomNumberGenerator.new()
 rng.seed=512
 var noise=0.0
 for n in notes.size():
  for i in samples:
   var t=float(i)/samples
   var a=TAU*notes[n]*float(i)/sound.mix_rate
   var wave=sin(a)+0.18*sin(2*a)
   if name=="splash":
    noise=lerpf(noise,rng.randf_range(-1,1),.38)
    wave=noise+0.3*sin(a*(1+t))
   var envelope=minf(1,t*18)*pow(1-t,1.6)
   data.encode_s16(2*(n*samples+i),int(6500*wave*envelope))
 sound.data=data
 return sound
