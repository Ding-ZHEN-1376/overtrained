import numpy as n, wave, pathlib
out=pathlib.Path(__file__).resolve().parents[1]/'game'
n.random.seed(4)
def sound(name,dur,func):
 t=n.arange(int(dur*44100))/44100
 a=func(t)*n.minimum(1,(dur-t)*18)*n.minimum(1,t*800)
 with wave.open(str(out/(name+'.wav')),'wb') as f:
  f.setparams((1,2,44100,0,'NONE',''))
  f.writeframes((n.tanh(a)*28000).astype('<i2').tobytes())
def noise(t,k=1):return n.convolve(n.random.randn(len(t)),n.ones(k)/k**.5,'same')
def note(t,f):return n.sin(6.283185*t*f)
e=n.exp
sound('impact',.53,lambda t:(note(t,47+97*e(-t*18))*1.6+noise(t,29)*.7)*e(-t*13)+noise(t)*.58*e(-t*43))
sound('iron',.42,lambda t:note(t,98+88*e(-t*18))*e(-t*15)+.22*(note(t,1333)+note(t,1597)+noise(t))*e(-t*12))
sound('whoosh',.32,lambda t:(noise(t,18)*.42+note(t,188-340*t)*.31)*n.sin(t*9.8)**3)
sound('break',2.5,lambda t:(noise(t,200)*1.26+note(t,51-9*t)+noise(t,9)*.36)*e(-t*1.67)+noise(t)*.62*e(-t*6))
sound('bonus',.83,lambda t:sum(note(t-i*.09,f)*e(-n.maximum(0,t-i*.09)*8)*(t>=i*.09)*.33 for i,f in enumerate([493.88,622.25,740,987.76,1480])))
sound('step',.22,lambda t:(.36*noise(t,50)+.41*note(t,85))*e(-t*23))
sound('rush',6,lambda t:(noise(t,56)*.48+note(t,40+t*8)*.28+noise(t)*.076)*(1-e(-t*4))*n.minimum(1,(6-t)*1.5))
def track(t):
 q=.25
 a=n.zeros(len(t))
 for j in range(64):
  f=[55,41.2,49,36.71,55,65.41,49,41.2][j//8]
  u=t-j*q; v=u[u>=0]; b=a[len(t)-len(v):]
  if j%4!=3:b+=.32*(note(v,f)+.42*note(v,f*2))*e(-v*6)
  if j%2==0:b+=.46*note(v,47+122*e(-v*27))*e(-v*16)
  if j%4==2:b+=.12*noise(v,3)*e(-v*23)
  b+=.047*noise(v)*e(-v*44)
  if j%8 in (0,3,6):b+=.096*note(v,f*[8,12,16,12,8,12,18,16][j%8])*e(-v*5)
 return a
sound('pulse',16,track)
sound('plate',.49,lambda t:.58*(note(t,69+127*e(-t*55))+.46*noise(t,22))*e(-t*15)+.21*(note(t,767)+note(t,1204)+noise(t)*.69)*e(-t*12)+.24*noise(t,7)*e(-abs(t-.068)*72))
sound('effort',.38,lambda t:(.7*note(t,64+34*e(-t*16))+.39*noise(t,27)+.12*noise(t,5))*e(-t*10))
