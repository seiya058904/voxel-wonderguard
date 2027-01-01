"""Fairground and deep-water orchestra. Run this script to render live cues.

All oscillators, waveguides and reflections here are offline. Only the small
finished mono samples are needed in the live spatial mixer.
"""
from math import pi
import numpy as np
from scipy.io import wavfile
from resonance import (SR, SOURCE, pulse, strike, bird, rush, noise, layer,
                       samples, fade, write, tone, ratchet, fizzy)


def reed(start, end, seconds, decay):
    t = np.arange(samples(seconds))/SR
    pitch = end+(start-end)*np.exp(-t*18)
    p = 2*pi*np.cumsum(pitch*(1+.014*np.sin(2*pi*6.74*t)))/SR
    wave = np.sin(p) + .575*np.sin(p*2.01) + .31*np.sin(p*2.996) + .28*np.sin(p*4.009)
    pressure = (1.-np.exp(-t*104))*np.exp(-t/decay)
    return fade(np.tanh(wave*1.2)*pressure, .023)


def arcade(notes, span, length):
    out = []
    for i, f in enumerate(notes):
        duration = span*1.93
        t = np.arange(samples(duration))/SR
        wave = np.sin(2*pi*f*t) + .23*np.sin(6*pi*f*t) + .151*np.sin(10*pi*f*t)
        wave *= np.minimum(1.,t*1920)*np.exp(-t/(span*.781))
        out.append((i*span,fade(wave,.023),.963**i))
    return layer(length,*out)


def cues():
    rumble = tone(155,54,.63,.159,.15)
    hoop = strike(277,.111,1)
    kick = noise(64,767,.56,.174)
    snap = noise(1271,7352,.241,.055)
    rain = rush(893,6891,.418,.227)
    chaff = ratchet(1053,.028,8)
    key = strike(792,.097,2)
    sounds = {
        # Soft transients for actions that can repeat up to ten times a second.
        "swift":layer(.306,(0,tone(1164,394,.211,.031,.098),.193),
                      (.011,rush(1260,6840,.233,.213),1.41),(.038,rush(781,3629,.124,.318),1.12),
                      (.0,tone(306,97,.218,.068,.189),.364),(.032,hoop,.083)),
        "drum":layer(.692,(0,strike(114,.123),.871),(0,kick,.611),
                     (.017,strike(190,.077,0),.413),(.027,noise(436,5492,.111,.018),.671),
                     (.048,rush(182,2134,.513,.261),.924),(.22,rumble,.241)),
        "skate":layer(.619,(0,rain,1.373),(.014,noise(2164,9211,.181,.073),1.93),
                      (.042,strike(1031,.125,2),.313),(.057,strike(1057,.091,1),.184),
                      (.079,rush(920,4802,.43,.217),.697),(.097,fizzy(1727,.327,16),.374)),
        "sax":layer(.45,(0,reed(417,291,.302,.073),.691),(.011,reed(294,445,.359,.092),.247),
                    (.014,rush(478,5146,.317,.091),.918),(.098,strike(983,.05,0),.123),(.036,snap,.464)),
        "umbra":layer(.354,(0,key,.083),(.003,noise(310,3970,.123,.041),.51),
                      (.011,rush(192,2180,.207,.241),1.16),(.001,tone(182,54,.297,.078,.385),.51),
                      (.012,reed(468,133,.296,.068),.29),(.069,pulse(683,.174,.057,-.537),.116)),
        "foam":layer(.403,(0,tone(201,592,.168,.039,.073),.51),(.031,tone(306,780,.137,.029,.023),.237),
                     (.044,noise(466,2630,.196,.051),.64),(.055,rush(889,5194,.2,.12),.981),
                     (.084,fizzy(596,.286,12),.576)),
        "dance":layer(.842,(0,rumble,.872),(.012,kick,2.051),(.019,noise(173,2444,.463,.158),1.095),
                      (.032,strike(126,.074,0),.53),(.056,noise(1612,6795,.356,.121),.891),
                      (.121,ratchet(397,.031,5),.311),(.157,hoop,.262),(.238,fizzy(1341,.35,9),.212)),
        "tokens":layer(.331,(0,snap,1.036),(.009,strike(331,.038),.521),
                       (.019,tone(521,116,.207,.057,.23),.536),(.041,arcade([622,311,197],.033,.163),.263)),
        "insert":layer(1.21,(0,strike(207,.164,1),.566),(.0,noise(139,1618,.671,.166),.731),
                       (.021,reed(131,76,.698,.312),.631),(.089,arcade([349,466,698,932,1396,1046],.099,.87),.411),
                       (.084,rumble,.51),(.21,rush(333,3710,.612,.547),.482)),
        "smash":layer(.732,(0,rumble,.942),(.0,noise(121,442,.426,.142),1.413),(.041,hoop,.356),
                      (.013,noise(691,3229,.445,.157),.963),(.043,arcade([349,233,174,116],.06,.42),.476),
                      (.031,strike(127,.084),.496),(.117,chaff,.168)),
        # Mechanized turret rank.
        "rotor":layer(.417,(0,tone(331,93,.27,.064,.421),.687),
                      (.007,strike(466,.039,1),.547),(.011,snap,1.076),(.018,rush(470,4351,.26,.2),1.237),
                      (.047,tone(1257,540,.182,.051,.141),.129),(.083,ratchet(704,.021,3),.239)),
        "salvo":layer(.68,(0,strike(363,.069,1),.449),(.016,rumble,.776),(.02,rush(162,2225,.541,.248),1.971),
                      (.081,noise(613,5221,.462,.203),1.73),(.046,rain,.921),(.01,ratchet(227,.031,4),.47)),
        "compress":layer(.633,(.003,strike(681,.054,1),.279),(.017,ratchet(1217,.017,3),.292),
                         (.043,noise(923,9520,.51,.271),1.073),(.032,rush(241,5530,.461,.25),1.134),
                         (.069,rush(842,8401,.413,.41),1.378),(.142,fizzy(1690,.412,16),.281)),
        "dipole":layer(.47,(.0,noise(2317,8579,.287,.065),1.13),(.011,tone(871,67,.197,.079,1.09),.578),
                       (.017,tone(638,87,.232,.084,.913),.29),(.032,rush(94,1650,.258,.13),1.227),
                       (.076,tone(358,133,.186,.051,1.431),.42),(.105,rain,.664)),
        "horizon":layer(.41,(0,tone(362,63,.302,.069,.912),.383),(.009,tone(276,93,.21,.084,.498),.241),
                        (.003,noise(283,2607,.29,.07),.594),(.038,rush(141,1357,.259,.276),.663),
                        (.012,reed(201,97,.198,.044),.237)),
        "solvent":layer(.42,(0,ratchet(634,.012,3),.339),(.018,rush(731,4133,.32,.18),1.348),
                        (.038,noise(498,6771,.212,.124),.583),(.016,tone(394,178,.192,.063,.469),.581),
                        (.064,fizzy(947,.332,19),.942)),
        "breach":layer(.908,(.0,tone(223,48,.6,.17,.41),.906),(.012,kick,1.323),(.024,noise(66,283,.691,.296),1.692),
                       (.05,noise(151,4872,.493,.163),1.566),(.086,ratchet(351,.024,8),.241),
                       (.13,rush(151,2248,.573,.23),.952),(.117,noise(1832,8835,.389,.189),.673)),
        "splashdown":layer(.393,(0,snap,.829),(.011,tone(431,102,.29,.065,.116),.661),
                           (.041,fizzy(652,.267,8),.737),(.027,noise(193,2481,.267,.104),1.079),(.032,hoop,.311)),
        "foghorn":layer(1.28,(0,rumble,.652),(.02,reed(117,93,1.22,.407),.643),
                        (.011,reed(164,139,1.16,.466),.417),(.067,rush(73,1131,1.1,.39),.99),
                        (.132,strike(493,.584,1,1.09),.218),(.43,fizzy(521,.677,21),.223)),
        "sonar":layer(1.078,(0,kick,.691),(.023,noise(86,1318,.73,.192),.972),
                      (.031,strike(688,.21,1,.729),.373),(.216,strike(688,.242,1,.721),.214),
                      (.094,fizzy(432,.654,19),.376),(.019,rumble,.58))
    }
    preview=[]
    for name,y in sounds.items():
        assert np.isfinite(y).all()
        preview.extend([write(name,y), np.zeros(3350,np.int16)])
    (SOURCE/"listen").mkdir(exist_ok=True,parents=True)
    wavfile.write(SOURCE/"listen"/"carnival.wav",32000,np.concatenate(preview))
    print(len(sounds),"cue masters")


if __name__ == "__main__":
    cues()
