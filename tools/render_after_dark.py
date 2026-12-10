"""Generate original seamless Nightfall night bed and three distant groans."""
import subprocess
from pathlib import Path
import numpy as np
from scipy import signal

SR = 32000
rng = np.random.default_rng(269)
path = Path("assets/audio")

def encode(name, out):
    clip = np.asarray(np.clip(out, -.83, .83), dtype="<f4")
    subprocess.run(["ffmpeg","-y","-v","error","-f","f32le","-ar",str(SR),"-ac","2" if clip.ndim==2 else "1",
                    "-i","-","-c:a","libvorbis","-q:a","3",str(path/(name+".ogg"))],
                   input=clip.tobytes(), check=True)

duration = 24
t = np.arange(SR * duration) / SR
tau = 2*np.pi
freqs = np.fft.rfftfreq(len(t), 1 / SR)
bed = np.zeros((len(t),2))
for ch in range(2):
    white = rng.normal(size=len(t))
    weighting = np.exp(-((freqs - 275)/220)**2) * np.minimum(1, freqs/60) + .16*np.exp(-((freqs-950)/690)**2)
    valley_air = np.fft.irfft(np.fft.rfft(white)*weighting,len(t))
    rolling = .69+.16*np.sin(tau*t/12+.33*ch)+.11*np.sin(tau*t/8+ch)
    # Integer periods across 24 s make layer and modulation meet continuously.
    mass = .038*np.sin(tau*45*t) + .023*np.sin(tau*90*t+.42) + .012*np.sin(tau*135*t+ch*.08)
    slow_pulse = .66+.27*np.cos(tau*t/6+.2)+.07*np.sin(tau*t/4)
    overtone = .008*np.sin(tau*177*t+np.sin(tau*t/12+ch)*.4)
    bed[:,ch] = .17*valley_air*rolling + mass*slow_pulse + overtone
encode("after_dark", bed)

for take, (length,base) in enumerate([(3.3,77.0),(4.1,66.0),(3.6,83.0)]):
    t = np.arange(round(SR*length))/SR
    hz=base*(1-0.22*t/length)+4*np.sin(tau*t*1.3+take)+2.5*np.sin(tau*t*4.4)
    phase=tau*np.cumsum(hz)/SR
    breath=smooth_imperfect=signal.sosfilt(signal.butter(2,[220,1320],fs=SR,btype="bandpass",output="sos"),rng.normal(size=len(t)))
    rough = np.sin(phase)+.42*np.sin(phase*2+.7)+.34*np.sin(phase*3+1.4)+.13*np.sin(phase*4)
    swell=np.clip(np.minimum(t/.48,(length-t)/.85),0,1)**1.5
    hesitation=.48+.32*np.sin(tau*t*(.48+take*.04)+.6)**2+.11*np.sin(tau*t*2.9+take)
    groan=.15*rough*swell*hesitation + .20*breath*swell
    groan=signal.sosfilt(signal.butter(2,[90,780],fs=SR,btype="bandpass",output="sos"),groan)
    mix=groan.copy()
    for offset,gain in [(0.095,.27),(.187,.16),(.329,.08)]:
        lag=round(offset*SR)
        mix[lag:]+=groan[:-lag]*gain
    encode(f"distant_infected_{take}", mix)
