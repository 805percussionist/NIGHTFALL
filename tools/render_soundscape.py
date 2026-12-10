"""Re-render Nightfall's original instrumental, fog bed and bell (NumPy/SciPy + FFmpeg)."""
import subprocess
from pathlib import Path

import numpy as np
from scipy import signal

SR = 32000
RNG = np.random.default_rng(14471)
OUT = Path("assets/audio")


def t(sec):
    return np.arange(round(SR * sec)) / SR


def encode(name, x):
    y = np.clip(x, -.88, .88)
    subprocess.run(
        ["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-f", "f32le",
         "-ar", str(SR), "-ac", "2" if y.ndim == 2 else "1", "-i", "pipe:0",
         "-c:a", "libvorbis", "-q:a", "4", str(OUT / (name + ".ogg"))],
        input=y.astype("<f4").tobytes(), check=True,
    )


def hz(note):
    return 440 * 2 ** ((note - 69) / 12)


def add(mix, at, wave, pan, gain):
    positions = (np.arange(len(wave)) + round(at * SR)) % len(mix)
    g = gain * np.array([np.sqrt((1 - pan) / 2), np.sqrt((1 + pan) / 2)])
    mix[positions] += wave[:, None] * g


def pluck(note, length):
    x = t(length)
    f = hz(note)
    return (np.sin(2 * np.pi * f * x) + .29 * np.sin(4 * np.pi * f * x)
            + .12 * np.sin(6 * np.pi * f * x) * np.exp(-3.2 * x)) * (
                1 - np.exp(-80 * x)) * np.exp(-2.9 * x)


def flute(note, length):
    x = t(length)
    phase = 2 * np.pi * hz(note) * x + .13 * np.sin(2 * np.pi * 4.7 * x)
    breath = signal.sosfilt(signal.butter(2, [1200, 5600], fs=SR, btype="bandpass",
                                         output="sos"), RNG.normal(size=len(x)))
    return (np.sin(phase) + .29 * np.sin(phase * 2) + .03 * breath) * (
        np.clip(np.minimum(x/.13, (length-x)/.22), 0, 1)**.9)


day = np.zeros((round(SR * 24), 2))
for n, chord in enumerate([[50,57,62,66],[47,54,62,66],[43,50,59,62],[45,52,59,64],
                           [50,57,62,69],[47,54,62,66],[43,50,59,66],[45,52,59,64]]):
    for k in range(5):
        add(day, n*3 + .38 + k*.42, pluck(chord[k%4], 2.2), -.5+k*.21, .074 if k else .10)
for at, note, length in [(0.7,69,.83),(1.6,74,1.3),(3.75,76,.63),(4.65,74,1.1),
                         (7,71,.62),(7.8,69,.63),(8.5,66,1.1),(10.6,69,1.35),
                         (13.1,74,.86),(14.1,78,1.3),(16.6,76,1.28),(19,74,.86),
                         (19.95,71,.62),(20.66,69,1.1),(22.9,66,.58)]:
    add(day, at, flute(note, length), .13, .105)
    add(day, at+.22, flute(note, length), -.25, .018)
encode("lantern_day", day)

x = t(24)
night = np.zeros((len(x), 2))
for i in range(2):
    wind = signal.sosfilt(signal.butter(3,[74,610],fs=SR,btype="bandpass",
                                      output="sos"),RNG.normal(size=len(x)))
    pulse = .55+.28*np.sin(2*np.pi*x/24+i)+.16*np.cos(2*np.pi*x/8+i)
    night[:,i] += .085*wind*pulse
    for f,a in [(54, .048),(73,.027),(108,.020),(146,.011)]:
        night[:,i] += a*np.sin(2*np.pi*f*x+.67*np.sin(2*np.pi*x/12+i*.85))*pulse
for at,n in [(4.3,50),(14.65,55),(20.5,49)]:
    add(night, at, pluck(n,3.0), -.38 if n%2 else .44,.055)
fade = np.minimum(1,np.minimum(x/.18,(24-x)/.18))
night *= fade[:,None]
encode("fog_bed",night)

x = t(5)
alarm = np.zeros((len(x),2))
for at, tone, power in [(0.02,294,.42),(.64,247,.31),(1.36,294,.28)]:
    z=t(3.2)
    w=sum(np.sin(2*np.pi*tone*m*z)*a*np.exp(-z*r) for m,a,r in [
        (1,.53,1.45),(2.01,.25,2.1),(2.74,.13,2.7),(4.39,.09,4.7)])
    add(alarm,at,w*(1-np.exp(-160*z))*(1-z/3.2),0,power)
encode("shelter_alarm",alarm)
