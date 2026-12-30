"""Design the unit-specific effects and soundscapes with deterministic synthesis.

Run from the repository with the existing NumPy, SciPy and FFmpeg tools.
No raw source takes are needed. The shipped .wav and .ogg files are pre-rendered.
"""
import argparse
import subprocess
import numpy as np
from scipy import signal
from scipy.io import wavfile
from master import SR, SOURCE, OUT, tone, noise, layer, master, write, fade, samples, chime

R = np.random.default_rng(47418)


def pulse(pitch, length, decay, depth=0.0, attack=.001):
    """Stretch-string or bell partial, with an initial pitch bend."""
    t = np.arange(samples(length)) / SR
    phase = 2*np.pi*np.cumsum(pitch * (1+depth*np.exp(-t*47))) / SR
    e = np.exp(-t/decay) * (1-np.exp(-t/attack))
    return fade(np.sin(phase) * e, .016)


def strike(hz, decay=.079, degree=0, duration=.46):
    """Wood, metal, porcelain, rubber. Each has its own inharmonic spectrum."""
    spectrum = [
        ((1, 1), (1.49, .36), (2.73, .46), (5.38, .18), (6.02, .11)),
        ((1, .55), (1.014, .45), (1.558, .32), (2.243, .19), (4.03, .14)),
        ((1, 1), (2.32, .24), (3.67, .29), (4.03, .19), (5.75, .08)),
        ((1, .77), (1.996, .49), (2.015, .36), (3.011, .28), (3.985, .12)),
    ][degree]
    return sum(pulse(hz*f, duration, decay/(1+.07*i), .19 if degree == 0 else .003)*a
               for i, (f, a) in enumerate(spectrum))


def rush(low, high, length=.26, centre=.28):
    """Air past a sharpened edge, with a moving spectral centre."""
    t = np.arange(samples(length)) / (SR*length)
    a = noise(low, high*.74, length, length)
    b = noise((low+high)*.43, high, length, length)
    u = np.clip(.42+t-centre, 0, 1)
    env = np.exp(-np.square((t-centre) / (.135+t*.19)))
    return (a*(1-u)+b*u)*env*1.71


def ratchet(hz, step=.032, count=5):
    return layer(.06+step*count,
                 *[(i*step, strike(hz*(1+i*.048), .012, 0, .073), .92**i) for i in range(count)],
                 *[(i*step, noise(1700,6900,.072,.009), .95**i) for i in range(count)])


def fizzy(hz, length=.28, count=11):
    items = []
    for _ in range(count):
        start = R.uniform(.0, .79*length)
        f = hz*R.uniform(.74, 1.71)
        items.append((start,tone(f*.63,f,.118,.027,.15),.26*R.uniform(.24,1.0)))
    return layer(length,*items)


def cues():
    swish = rush(460,6100)
    wood = strike(244,.06)
    deep = tone(182,56,.53,.113,.13)
    pop = tone(532,119,.153,.041,.18)
    zing = strike(1244,.129,1)
    tick = ratchet(515)
    ember = noise(150,1230,.59,.132)
    jet = rush(840,7010,.44,.34)
    fizz = fizzy(1122)
    blast = layer(.81,(.0,deep,.82),(.008,ember,1.94),(.048,noise(47,539,.78,.249),1.59))
    # Six families arranged in the same order as the model atlas. Existing
    # core samples cover the original gun, blade, bolt, frost and sun voices.
    sounds = {
        "harpoon":layer(.37,(0,swish,1),(.021,zing,.37),(.019,tone(1276,351,.19,.044),.26),(.044,noise(2270,10561,.26,.045),.62)),
        "sushi":layer(.27,(0,strike(521,.027),.53),(.012,noise(380,2899,.166,.065),.73),(.046,strike(372,.028),.57),(.077,tone(446,207,.093,.035),.44)),
        "feather":layer(.37,(.0,pulse(345,.26,.058,.24),.56),(.009,pulse(674,.22,.049,.22),.26),(.009,rush(1367,8470,.29,.31),1.49),(.06,zing,.106),(.109,swish,.26)),
        "longbow":layer(.324,(0,wood,.57),(.014,pulse(196,.19,.048,.68),.88),(.014,pulse(402,.22,.041,.43),.49),(.03,swish,1.4),(.053,ratchet(810,.011,3),.21)),
        "fuse":layer(.62,(0,deep,.68),(.009,pop,.55),(.008,noise(187,1920,.48,.108),1.26),(.044,rush(1620,6710,.38,.21),.97),(.038,tone(650,1699,.49,.201,.033),.099)),
        "basalt":layer(.56,(0,deep,.91),(.01,ratchet(229,.031),.64),(.014,ember,1.32),(.061,noise(90,1820,.47,.211),.78)),
        "gravity":layer(.67,(.0,tone(420,59,.61,.18,.54),.72),(.043,tone(219,43,.42,.16,.3),.69),(.01,rush(41,1880,.47,.27),1.33),(.027,zing,.134)),
        "trebuchet":layer(.54,(0,ratchet(331,.027),.52),(.008,wood,.86),(.046,pulse(129,.366,.088,.41),.76),(.052,rush(341,3601,.4,.24),1.71)),
        "rocket":layer(.58,(0,strike(418,.041,1),.52),(.018,deep,.77),(.01,tick,.48),(.049,jet,1.41),(.037,rush(156,2288,.48,.33),1.54)),
        "lotus":layer(.67,(0,rush(415,4190,.56,.28),1.12),(.009,strike(803,.162,2),.41),(.078,strike(1205,.19,2),.27),(.122,fizz,.41)),
        "antler":layer(.62,(.0,wood,.34),(.012,ratchet(1054,.028),.47),(.01,noise(1047,9207,.43,.108),.69),(.083,jet,.77),(.047,zing,.23)),
        "paper":layer(.44,(0,swish,1.74),(.04,noise(1730,9730,.21,.043),.89),(.097,swish,.79),(.125,noise(610,7431,.17,.041),.74),(.059,strike(595,.072,0),.38)),
        "petals":layer(.641,(.0,rush(940,3944,.44,.26),1.17),(.027,strike(1144,.151,3),.22),(.092,strike(1363,.173,3),.14),(.088,fizzy(1348,.38,24),.37)),
        "stardust":layer(.728,(0,strike(651,.24,1),.31),(.025,jet,.91),(.05,fizzy(2055,.46,26),.35),(.095,tone(481,129,.38,.139,.22),.37)),
        "dragon":layer(.41,(.0,tone(696,221,.296,.076,.49),.38),(.022,tone(1218,121,.23,.09,1.27),.28),(.018,swish,1.43),(.019,noise(115,8107,.24,.07),1.17)),
        "storm":layer(.57,(0,noise(670,8489,.32,.072),.83),(.011,tone(710,75,.23,.073,1.41),.61),(.032,noise(107,2069,.451,.148),1.49),(.05,deep,.66)),
        "static":layer(.416,(0,noise(2700,8119,.24,.064),.81),(.021,tone(376,147,.31,.079,1.17),.45),(.017,ratchet(1745,.019),.22),(.07,tone(301,91,.19,.042,.84),.43)),
        "tide":layer(.514,(.0,tone(617,87,.38,.081,.44),.66),(.024,rush(271,5310,.399,.15),1.63),(.037,noise(147,1260,.42,.16),.81),(.092,fizzy(746,.31,14),.79)),
        "thunder":layer(.461,(.0,strike(478,.091,1),.28),(.014,tone(1324,131,.26,.059,1.17),.38),(.016,noise(561,7316,.25,.073),1.15),(.071,rush(96,1940,.28,.18),1.31)),
        "lantern":layer(.29,(0,tone(559,257,.26,.057,.25),.44),(.01,noise(363,3408,.24,.084),.77),(.046,swish,.36)),
        "prism":layer(.293,(.0,tone(704,209,.245,.057,.29),.29),(.003,strike(827,.054,1),.28),(.03,rush(870,4900,.18,.224),.94)),
        "pollen":layer(.284,(.0,swish,.93),(.002,pulse(399,.243,.055,.137),.37),(.016,pulse(787,.23,.061,.05),.18),(.036,noise(2350,8540,.18,.056),.49)),
        "helios":layer(.278,(.0,rush(790,4103,.23,.18),.77),(.008,tone(391,247,.219,.069,.28),.54),(.016,zing,.082)),
        "eclipse":layer(.336,(0,tone(480,141,.249,.103,.56),.38),(.002,tone(699,258,.257,.072,.27),.37),(.013,noise(97,2607,.27,.063),.68)),
        "bamboo":layer(.34,(.0,strike(622,.047),.43),(.029,wood,.47),(.029,swish,.94),(.065,noise(1744,8230,.28,.062),.47)),
        "bubble":layer(.361,(.0,pop,.53),(.033,fizzy(537,.287,10),.88),(.03,noise(441,3197,.275,.077),.57)),
        "frond":layer(.38,(0,noise(1362,4628,.24,.108),.74),(.049,swish,.84),(.071,strike(738,.044),.3),(.131,swish,.43)),
        "mushroom":layer(.302,(.0,strike(359,.064,3),.41),(.01,pop,.32),(.036,fizzy(816,.24,6),.7),(.019,swish,.83)),
        "potion":layer(.38,(.0,strike(870,.059,2),.35),(.012,rush(724,3701,.23,.22),.74),(.071,fizzy(801,.28,14),.83),(.101,strike(1451,.079,2),.24)),
        "peony":layer(.76,(.0,blast,.97),(.054,noise(1607,7840,.52,.113),.89),
            *[(.104+.037*i,noise(350,5711,.127,.025),.67) for i in range(7)]),
        "fault":layer(.83,(.0,blast,1.24),(.067,ratchet(162,.023,9),.51),(.096,noise(94,471,.64,.281),1.01)),
        "singularity":layer(.81,(.0,tone(167,44,.47,.168,.35),.73),(.02,rush(94,1710,.66,.41),1.29),(.1,rush(970,4950,.5,.56),.38),(.27,strike(324,.146,1),.22)),
        "orchard":layer(.83,(.0,blast,.94),(.058,ratchet(242,.031,7),.57),(.089,noise(1620,6510,.51,.151),.96),(.158,strike(1077,.076,2),.19)),
        "vent":layer(.88,(.0,blast,.86),(.023,strike(338,.09,1),.35),(.057,jet,1.18),(.094,noise(1260,7021,.66,.237),.91),(.213,rush(916,4400,.42,.27),.88)),
        "chip":layer(.31,(.0,ratchet(347,.02,4),.55),(.039,noise(161,3221,.23,.067),1.08),(.021,pulse(167,.27,.07,.83),.65)),
        "pop":layer(.262,(.002,tone(393,118,.21,.057,.44),.62),(.014,fizzy(806,.194,6),.77),(.0,noise(440,3840,.14,.042),.92)),
        "crystal":layer(.363,(.0,strike(1157,.047,2),.38),(.006,noise(1367,7237,.231,.062),.93),(.038,ratchet(815,.021),.26),(.01,pop,.43)),
        "leaves":layer(.32,(0,swish,.72),(.054,noise(880,5701,.246,.079),.89),(.018,wood,.42),(.035,strike(737,.041),.21)),
        "wheels":layer(.416,(.0,tick,.45),(.024,strike(383,.067,1),.42),(.016,tone(448,114,.24,.084,.231),.61),(.044,noise(455,5307,.3,.071),.83)),
    }
    review = []
    for name, cue in sounds.items():
        assert np.isfinite(cue).all()
        review.extend([write(name,cue),np.zeros(4300,np.int16)])
    (SOURCE/"listen").mkdir(parents=True,exist_ok=True)
    wavfile.write(SOURCE/"listen"/"voices.wav",32000,np.concatenate(review))
    print(len(sounds),"unit and action cues")


def bird(base, duration, curve):
    """Frequency-shaped trill with a quiet, shorter upper partial."""
    t = np.arange(samples(duration)) / SR
    a = t/duration
    f = np.interp(a,np.linspace(0,1,len(curve)),curve) * base
    f *= 1 + .018*np.sin(2*np.pi*t*23)
    phase = 2*np.pi*np.cumsum(f)/SR
    env = np.sin(np.pi*a)**1.34 * (.85+.15*np.sin(2*np.pi*17.8*t))
    return env*(np.sin(phase)+.102*np.sin(2*phase))


def field(name, seconds, index):
    """An independent stereo scene. Equal-power seam, atmospheric stereo width."""
    import master as m
    m.RNG = np.random.default_rng(7021+index)
    rnd = np.random.default_rng(1143+index)
    N=samples(seconds)
    t=np.arange(N)/SR
    y=np.zeros((N,2))

    def bed(low,high,amplitude,pace,offset):
        common=noise(low,high,seconds,700)
        for side in (0,1):
            local=noise(low,high,seconds,700)
            pan=.82+.13*np.sin(t*pace+offset+side*.6)+.09*np.sin(t*pace*.27+side*1.3)
            y[:,side]+=amplitude*(common*.57+local*.48)*pan

    def place(when,sound,gain,pan=0.,reflect=.13):
        for angle,delay,value in [(pan,0.,1.),(-pan,.143,reflect),(-pan*.59,.287,reflect*.43)]:
            start=samples(when+delay)
            n=min(N-start,len(sound))
            if n>0:
                direction=np.sqrt([1.-angle,1.+angle])
                y[start:start+n]+=sound[:n,None]*gain*value*direction

    if name=="waterwheel":
        bed(167,890,.22,.633,1)
        bed(1711,4921,.062,.95,2)
        for i in range(26):
            p=1.64*i+.88+rnd.uniform(-.04,.04)
            place(p,strike(137+rnd.uniform(-8,8),.122),.036,-.46)
            place(p+.06,rush(191,1530,.68,.27),.067,-.46)
            if i%3==0:place(p+.15,fizzy(603,.61,19),.034,-.47)
        for p,f,x in [(3.25,1760,.58),(10.383,1882,-.53),(19.23,1678,.19),(31.56,2024,.46),(37.81,1648,-.24)]:
            place(p,bird(f,.194,[.9,1.,1.19,1.03]),.034,x,.29)
            place(p+.234,bird(f,.306,[1.19,1.,.883,1.14]),.029,x,.29)
    elif name=="ridge":
        bed(87,790,.36,.49,1.2)
        bed(1024,4607,.069,.67,3.)
        for n in range(27):
            stamp=rnd.uniform(.39,seconds-.8)
            k=rnd.uniform(1.,3.7)
            place(stamp,rush(1422,6901,k,rnd.uniform(.2,.7)),.042,rnd.uniform(-.9,.9))
        for n,f in enumerate([659,880,988,784,659]):
            time=[3.61,3.94,13.76,21.04,34.7][n]
            place(time,strike(f,.573,1,2.64),.041,.41,.34)
        for v in [6.5,20.3,26.75]:
            place(v,bird(1048,.47,[1.,1.24,.91]),.021,-.36,.46)
            place(v+.53,bird(816,.42,[1.09,1.,.87]),.018,-.54,.38)
    elif name=="docks":
        bed(66,628,.29,.64,2.6)
        bed(965,2911,.067,.78,1.3)
        for n in range(12):
            stamp=3.59*n+rnd.uniform(.1,.5)
            k=rnd.uniform(2.84,4.75)
            place(stamp,rush(68,1765,k,.33),.29,-.63)
            place(stamp+.63,rush(273,4811,k,.27),.142,.43)
            place(stamp+.87,fizzy(485,1.76,63),.067,-.86)
        for t0 in [6.73,21.15,35.52]:
            place(t0,strike(427,1.4,1,4.1),.046,.62,.28)
            place(t0+.391,strike(429,.66,1,3.38),.025,.58,.22)
        place(12.49,bird(723,.83,[.97,1.6,1.87,1.06,.95]),.039,-.64,.2)
        place(13.57,bird(805,.67,[.93,1.45,1.73,1.01]),.032,-.5,.2)
    elif name=="pages":
        bed(134,932,.25,.69,.1)
        bed(1103,3246,.033,.74,5.8)
        for k,at in enumerate([2.4,10.7,18.3,27.8,36.3]):
            direction=(-1)**k
            place(at,rush(1630,7460,.51,.57),.123,.34*direction)
            place(at+.16,rush(404,3988,.746,.431),.235,0)
            place(at+.44,rush(1860,6461,.4,.33),.105,-.58*direction)
            place(at+.61,strike(206,.121),.031,-.62*direction)
        for k in range(25):
            at=rnd.uniform(.37,seconds-.5)
            place(at,noise(1710,6730,.116,.046),.052,rnd.uniform(-.79,.79))
        for a in [5.71,23.82,32.18]:
            place(a,strike(880,.634,2,2.41),.014,.14,.29)
            place(a+.33,strike(1318,.536,2,2.3),.019,.54,.24)
    elif name=="escapement":
        bed(83,417,.34,.77,1.9)
        bed(691,2382,.083,.53,2.9)
        for j in range(43):
            a=j+.52
            place(a,strike(331 if j%2 else 292,.038,0,.197),.048,.12 if j%2 else -.12)
            place(a+.016,noise(1371,4823,.158,.046),.078,.02)
            if j%6==0:
                place(a+.23,ratchet(386,.056,6),.024,-.63)
        for note,a,x in [(392,3.7,.26),(197,4.4,.35),(587,18.44,-.61),(493,27.055,-.43),(244,35.63,.31)]:
            place(a,strike(note,1.36,1,5.7),.044,x,.36)
    elif name=="rails":
        bed(124,832,.251,.73,1.36)
        bed(911,5167,.038,.37,1.2)
        for j in range(76):
            a=j*.55+.26
            drive=np.sin(.33*a-.74)
            g=.38+.55*np.square(drive)
            place(a,noise(77,768,.274,.082),.25*g,drive*.61)
            place(a+.082,strike(171,.047),.046*g,drive*.61)
            place(a+.187,noise(1025,5908,.126,.057),.058*g,drive*.61)
        for at in [5.5,24.3,35.38]:
            place(at,rush(731,4240,1.53,.271),.16,-.55)
            place(at+.52,strike(733,.44,1,2.1),.022,-.45)
            place(at+.87,strike(737,.46,1,2.11),.021,-.48)
        for i in range(2):
            a=14.16+i*.758
            for freq in (481,605,721):
                place(a,pulse(freq,.623,.332,.005,.11),.027,.52,.31)
    elif name=="streamers":
        bed(121,896,.313,.529,.717)
        bed(832,4122,.071,.65,.419)
        # Large silk fish, the bamboo wind spinners and the pendant bells.
        for n in range(13):
            when=rnd.uniform(.27,seconds-2.2)
            pan=rnd.uniform(-.81,.74)
            place(when,rush(178,3089,1.784,.384),.081,pan)
            for j in range(rnd.integers(3,7)):
                place(when+.184*j,rush(788,5291,.298,.42),rnd.uniform(.034,.081),pan-.13*j/7)
        for i in range(7):
            when=[2.04,6.47,13.86,18.244,23.48,28.03,36.47][i]
            side=.711 if i%2 else -.48
            for step,f in enumerate(rnd.choice([587.33,880,987.77,1318.51,1760],size=3,replace=False)):
                delay=.091*step+.073*(i%3)+.117*step**2
                place(when+delay,strike(f,.516,1,1.81),.033*(1-.16*step),side,.34)
            if i in (1,4,5):
                place(when+.72,bird(1504,.284,[.76,.9,1.12,1.13,.914]),.022,-side*.73)
                place(when+1.21,bird(1497,.486,[.91,1.05,.83,.92,.79]),.021,-side*.81)
    elif name=="hull":
        bed(42,269,.349,.728,1.64)
        bed(251,980,.095,.61,.45)
        for n in range(25):
            when=rnd.uniform(.11,seconds-1.7)
            side=rnd.uniform(-.81,.77)
            for j in range(rnd.integers(3,9)):
                f=rnd.uniform(178,772)
                rise=1+j*.012
                place(when+(j**.81)*.182,tone(f*.59,rise*f,.187,.036,.049),rnd.uniform(.008,.059),side,.153)
        for at,side in [(3.13,.42),(10.57,-.61),(21.84,.71),(31.8,-.17)]:
            place(at,rush(51,811,4.28,.579),.169,side)
            place(at+.077,rush(122,1653,3.64,.484),.051,-side)
            place(at+1.283,pulse(181,2.67,1.292,.036,.332),.026,side,.47)
            place(at+1.518,pulse(271,2.28,1.287,.061,.227),.018,side,.49)
        for i in [4.88,14.71,30.927,35.671]:
            place(i,strike(398,.476,1,2.31),.022,.113,.632)
            place(i+.391,strike(411,.56,1,2.67),.015,-.37,.51)
    else:
        raise ValueError("Unknown soundscape "+name)
    # The periodic escapement and rails run on their own transport beats.
    seam=seconds-40 if name!="rails" else seconds-39.6
    n=samples(seam)
    a=np.linspace(0,np.pi*.5,n)[:,None]
    y[:n]=y[-n:]*np.cos(a)+y[:n]*np.sin(a)
    y=y[:-n]
    pcm=master(name,y,-26.7,.68)
    path=OUT/(name+".ogg")
    subprocess.run(["ffmpeg","-n","-v","error","-f","s16le","-ar",str(SR),"-ac","2","-i","pipe:0",
                    "-c:a","libvorbis","-q:a","4",str(path)],input=pcm.tobytes(),check=True)
    print(name,len(y)/SR,"seam",abs(pcm[0].astype(int)-pcm[-1]).max()/32768.,flush=True)


def atmospheres():
    for idx,title in enumerate(["waterwheel","ridge","docks","pages","escapement","rails","streamers","hull"]):
        field(title,42.,idx)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("mode",choices=["cues","ambient","all"],default="all",nargs="?")
    mode = parser.parse_args().mode
    if mode in ("all","cues"):
        cues()
    if mode in ("all","ambient"):
        atmospheres()
