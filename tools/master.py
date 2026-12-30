"""Master the private original recordings into loopable Vorbis and action cues.

The game only needs the rendered assets in game/audio. This optional authoring
tool uses the existing local NumPy/SciPy and FFmpeg installation.
"""
from pathlib import Path
import subprocess
import numpy as np
from scipy.io import wavfile
from scipy import signal

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "scratch"
OUT = ROOT / "game" / "audio"
SR = 48000
RNG = np.random.default_rng(2402)

def samples(sec):
    return int(round(SR * sec))

def source(name):
    fs, raw = wavfile.read(next((SOURCE / name).glob("*.wav")))
    assert fs == SR and raw.shape[1] == 2
    return raw / 32768.

def master(name, raw, target_db=-22, peak=.87):
    rms = np.sqrt(np.mean(raw*raw))
    fit = min(peak / np.max(np.abs(raw)), 10 ** (target_db / 20) / rms)
    out = (raw * fit * 32767.).round().astype("<i2")
    return out

def music(name, seam, duration, volume, matched=False):
    x = source(name)[:samples(duration), :]
    # Rotate a short equal-power tail over the start. After wrapping, the new
    # first sample immediately follows the last unmodified sample of the tail.
    n = samples(seam)
    theta = np.linspace(0, .5 * np.pi, n)[:, None]
    left, right = np.cos(theta), np.sin(theta)
    if matched:
        # Acoustically identical reprise. A constant sum avoids a gain bump.
        left, right = left**2, right**2
    x[:n] = x[-n:] * left + x[:n] * right
    pcm = master(name, x[:-n], volume)
    subprocess.run(["ffmpeg", "-n", "-v", "error", "-f", "s16le", "-ar", str(SR),
                    "-ac", "2", "-i", "pipe:0", "-c:a", "libvorbis", "-q:a", "5",
                    str(OUT / (name+".ogg"))], input=pcm.tobytes(), check=True)
    print(name, len(pcm)/SR, np.abs(np.diff(pcm[[0,-1]].astype(float), axis=0)).max()/32768.)

def fade(x, seconds=.032):
    n = min(samples(seconds), len(x)//2)
    x[-n:] *= np.cos(np.linspace(0, np.pi*.5,n))**2
    x[:96] *= np.linspace(0,1,96)
    return x

def write(name, cue, peak=.78):
    # Mono positioned at playback. Short reflections add size without a long
    # reverb tail when forty weapons are firing.
    cue = cue.copy()
    for delay, gain in ((.019, .078), (.045,.045)):
        n = samples(delay)
        cue[n:] += cue[:-n]*gain
    cue = signal.sosfilt(signal.butter(2,40,fs=SR,btype="high",output="sos"),cue)
    cue = fade(np.tanh(cue/(np.max(abs(cue))+.00001)*1.25))
    cue = master(name,signal.resample_poly(cue,2,3),-17,peak)
    wavfile.write(OUT / (name + ".wav"),32000,cue)
    return cue

def layer(length, *tracks):
    y = np.zeros(samples(length))
    for start,x,amp in tracks:
        s = samples(start)
        n = min(len(y)-s,len(x))
        if n > 0: y[s:s+n] += x[:n]*amp
    return y

def tone(freq, end, length, tau, mod=0):
    t=np.arange(samples(length))/SR
    phase=np.pi*2*np.cumsum(end+(freq-end)*np.exp(-t*6/length))/SR
    return fade(np.sin(phase+mod*np.sin(phase*2.076))*np.exp(-t/tau))

def noise(lo,hi,length,tau):
    n=samples(length)
    a=signal.sosfilt(signal.butter(3,[lo,hi],fs=SR,btype="bandpass",output="sos"),RNG.normal(0,1,n))
    return fade(a/(np.max(np.abs(a))+.0001)*np.exp(-np.arange(n)/SR/tau))

def cut(x,start,end,speed=1.0):
    q=x[samples(start):samples(end)].mean(axis=1)
    q=q[max(0,np.argmax(abs(q)>.008*np.max(abs(q)))-220):]
    q=signal.resample_poly(q,100,int(100*speed))
    return fade(q/np.max(abs(q)))

def chime(notes,duration,spacing=.088):
    return layer(duration,*[(spacing*i,tone(f,f,.65,.145,.07),.65) for i,f in enumerate(notes)],
                 *[(spacing*i,tone(f*2.01,f*2.01,.46,.074),.13) for i,f in enumerate(notes)],
                 *[(spacing*i,tone(f*.5,f*.5,.79,.208),.27) for i,f in enumerate(notes)])

def foley():
    m, s = source("mech"), source("mystic")
    punch = cut(m,3.45,4.32)
    latch = cut(m,6.42,7.37)
    clank = cut(m,13.4,15.2)
    ice = cut(s,15.88,17.98)
    shock = cut(s,.12,1.71)
    splash = cut(s,7.08,8.95)
    blast = cut(m,.52,2.1)
    sounds = {
      "tap": layer(.17,(0,tone(940,362,.14,.027),1),(.014,tone(1280,1280,.13,.042),.28)),
      "no": layer(.22,(0,tone(243,159,.16,.08,.16),.68),(.08,tone(222,135,.12,.062),.65)),
      "pick": chime([659,988],.28,.059),
      "build": layer(.56,(0,latch,.77),(.09,chime([392,587,784],.46,.072),.54)),
      "upgrade": layer(.84,(.0,clank,.47),(.01,chime([440,659,880,1319],.79,.082),.8)),
      "sell": chime([1568,1319,784],.45,.058),
      "wave": chime([293.66,440,587.33],.74,.114),
      "clear": chime([659.25,783.99,1174.66],.9,.088),
      "coin": chime([1318,1760],.22,.043),
      "victory": layer(2.4,(0,chime([392,494,587,784,988,1175,1568],2.3,.129),.65),(.83,chime([587,784,988],1.53,.026),.47),(.84,noise(6000,12900,1,.28),.24)),
      "defeat": chime([392,370,330,294,196],2.1,.226),
      "leak": layer(.44,(0,tone(510,159,.41,.166,.22),.67),(.09,noise(480,2100,.25,.08),.45)),
      "bolt": layer(.238,(0,cut(m,11.73,12.11,1.16),.46),(.0,tone(448,108,.14,.039),.57),(.025,punch,.26)),
      "blade": layer(.25,(0,clank,.28),(.016,noise(1100,5700,.18,.059),.52),(.019,tone(1320,626,.21,.059,.13),.14)),
      "mortar": layer(.6,(0,punch,.92),(.022,tone(144,51,.56,.154,.17),.46),(.066,blast,.41)),
      "impact": layer(.97,(0,blast,.88),(.01,tone(119,44,.74,.14,.28),.46),(.07,noise(75,700,.81,.249),.82),(.17,ice,.13)),
      "frost": layer(.58,(0,ice,.77),(.05,shock,.31),(.059,chime([1760,2349,2637],.43,.032),.15)),
      "arc": layer(.31,(0,shock,.83),(.0,tone(1846,125,.23,.051,1.36),.43),(.021,tone(583,91,.15,.051,.43),.36),(.082,noise(3300,9200,.23,.056),.76)),
      "sun": layer(.26,(0,tone(783,392,.35,.083,.46),.31),(.012,tone(1210,232,.36,.063,.17),.41),(.015,noise(1150,5300,.27,.063),.47)),
      "bloom": layer(.381,(0,splash,.94),(.052,tone(288,820,.16,.064,.2),.42),(.028,tone(422,180,.143,.037,.31),.42)),
      "crack": layer(.34,(0,cut(m,9.6,10.06,1.5),.62),(.01,clank,.67),(.007,tone(328,62,.25,.064),.73)),
      "cast": layer(.5,(0,tone(187,912,.5,.27,.34),.42),(.04,noise(875,4010,.44,.43),.51),(.1,ice,.17)),
      "slam": layer(1.63,(0,blast,.96),(.034,cut(m,9.61,10.31,.68),.74),(.081,tone(146,41,1,.32,.44),.57),(.05,noise(60,660,1.29,.402),1.16),(.23,ice,.21)),
      "warning": layer(1.2,(0,tone(109,82,1.18,.42,.45),.7),(.015,tone(164,123,.98,.45,.28),.62),(.09,clank,.68)),
    }
    review = []
    for name,cue in sounds.items():
        review.extend([write(name,cue),np.zeros(5000,np.int16)])
    wavfile.write(SOURCE/"listen"/"cues.wav",32000,np.concatenate(review))

if __name__ == "__main__":
    music("sunrise",1.,85.35,-20.6)
    music("maple",.8,90.55,-20.6)
    music("harbor",1.9,94,-20.6)
    music("boss",.6,61.28,-19.9)
    music("folio",1.23,87.65,-21.6)
    music("orrery",4.42,95.84,-21.9)
    music("parade",.71,85.85,-21.3)
    music("kites",1.48,81.48,-21.0,matched=True)
    music("bathys",4.2,105.91646,-21.6)
    music("banners",1.564,51.564,-20.1,matched=True)
    music("breaker",1.7,49.7,-20.18,matched=True)
    music("punchcard",1.326,46.326,-20.17,matched=True)
    music("convoy",1.854,49.854,-20,matched=True)
    music("dulce",1.184,53.91127,-20.25)
    music("valley",2.3,39,-25.)
    foley()
