"""A short original waltz for softly struck keys, celesta, and a quiet string pad."""
import math, subprocess, wave
from pathlib import Path
import numpy as np
import imageio_ffmpeg as ff

base=Path(__file__).resolve().parents[1]
sr=44100
dur=36
n=dur*sr
pulse=.75
rng=np.random.default_rng(717)
notes=np.zeros((n,2))

def voice(start, midi, loud, kind='key', pan=0., hold=1.):
    start=int((start*pulse+.06)*sr)
    freq=440*2**((midi-69)/12)
    length={'key':5.8,'pad':5.4,'glass':3.8}[kind]*hold
    t=np.arange(int(sr*length))/sr
    if kind=='pad':
        a=2*np.pi*t*freq+.032*np.sin(2*np.pi*t*3.1)
        tone=np.sin(a)+.7*np.sin(a*1.00165)+.43*np.sin(a*2.0011)+.15*np.sin(3*a)
        tone*=np.sin(np.pi*t/length)**2*.45
    elif kind=='glass':
        tone=np.zeros(len(t))
        for k,amp,decay in [(1,1,1.3),(2.003,.26,1.05),(3.993,.077,.38),(5.415,.029,.21)]:
            tone+=amp*np.sin((2*np.pi*freq*k)*t)*np.exp(-t/decay)
        tone*=1-np.exp(-t*156)
    else:
        tone=np.zeros(len(t))
        decay=np.clip((72-midi)*.039+1.10,.7,2.3)*hold
        for k,amp in enumerate([1,.39,.165,.091,.038,.012,.009],1):
            a=np.pi*2*freq*k*(1+.000116*k*k)*t
            tone+=amp*(.64*np.sin(a)+.36*np.sin(a*1.00145))*np.exp(-t*(1+.4*(k-1)**1.32)/decay)
        tone*=1-np.exp(-t*91)
        tone+=rng.normal(0,.009,len(t))*np.exp(-t*35)*np.minimum(1,t*1000)
    tone*=loud*np.clip((length-t)*8,0,1)
    channels=tone[:,None]*np.sqrt(np.array([(1-pan)/2,(1+pan)/2]))
    where=(start+np.arange(len(t)))%n
    notes[where]+=channels

# Eight bars in D major. The second statement answers the first an octave higher.
bars=[(38,45,54,61,64),(33,45,52,59,61),(35,42,50,57,61),(31,43,50,57,59),
      (40,47,55,59,62),(33,45,52,57,62),(38,45,54,57,64),(38,45,54,61,66)]
melody=[(0,69),(.68,73),(1.05,76),(2.45,74),(3.08,73),(4.33,69),(5.1,64),
        (6.1,66),(7.07,69),(8.51,73),(9.06,71),(10.52,69),(11,66),
        (12.05,67),(12.71,71),(13.07,74),(14.34,78),(15.06,76),(16.12,73),
        (17.45,69),(18.1,74),(19.04,69),(20.43,66),(21.02,62)]
for repeat in [0,24]:
    for bar,chord in enumerate(bars):
        start=repeat+3*bar
        voice(start,chord[0],.238,pan=-.18)
        for i in range(1,5):
            voice(start+.35*(i+.27)+rng.uniform(-.026,.026),chord[i],.122-.012*i,pan=(i-2)*.23)
            if i>=2:voice(start-.6,chord[i],.061,'pad',(-1)**i*.54)
        if bar in [0,2,3,5]:
            voice(start+2.4,chord[2]+12,.078,pan=.32)
    for when,key in melody:
        voice(when+repeat,key,.212+rng.uniform(-.034,.02),pan=.08+.21*np.sin(when))
        if when in [1.05,6.1,9.06,14.34,18.1] or (repeat and when in [4.33,10.52,16.12]):
            voice(when+repeat+.025,key+12,.052,'glass',-.29)
    if repeat:
        for beat, key in [(4.68,76),(8,78),(13.5,79),(19.55,81),(20.21,78),(21.22,74)]:
            voice(repeat+beat,key,.07,'glass',.48)
wet=np.zeros_like(notes)
for i in range(2):
    t=np.arange(int(sr*3.8))/sr
    ir=rng.normal(size=len(t))*np.exp(-t*2.15)*(1-np.exp(-t*36))
    ir[:int(.027*sr)]=0
    ir/=np.linalg.norm(ir)
    for dt,amp in [(.051,.23),(.091,.19),(.143,.12)]:
        ir[int((dt+.014*i)*sr)]+=amp
    wet[:,i]=np.fft.irfft(np.fft.rfft(.76*notes[:,i]+.24*notes[:,1-i])*np.fft.rfft(ir,n),n)
mix=notes+.335*wet
mix=.75*mix/np.max(np.abs(mix))
print('RMS',20*np.log10(np.mean(mix**2)**.5))
with wave.open(str(base/'.work/score.wav'),'wb') as out:
    out.setparams((2,2,sr,0,'NONE',''))
    out.writeframes((32767*mix).astype('<i2').tobytes())
subprocess.run([ff.get_ffmpeg_exe(),'-loglevel','error','-y','-i',str(base/'.work/score.wav'),'-b:a','160k',str(base/'assets/nocturne.mp3')],check=True)
