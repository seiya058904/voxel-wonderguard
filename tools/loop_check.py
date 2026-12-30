"""Rank candidate instrumental loop lengths against the opening performance.

Only needed when mastering new music. Input files are the authoring WAVs in
scratch/<name>/, not required at runtime. Listen across the proposed seam
before adding final cut points to master.py.
"""
import argparse

import numpy as np
from scipy import signal

from master import SR, source, samples


def find_seams(name, window=2., tail=0., span=0.42, offset=0.):
    clip = source(name)
    n = samples(window)
    mono = clip[samples(offset):].mean(axis=1)
    probe = mono[:n]
    target = np.linalg.norm(probe)
    energy = np.r_[0., np.cumsum(mono**2)]
    corr = signal.correlate(mono, probe, "valid", method="fft")
    rms = np.sqrt(np.maximum(energy[n:] - energy[:-n], 1e-12))
    corr /= np.maximum(1e-12, target*rms)
    l = max(samples(30.), round(len(clip)*(1-span)))
    r = len(corr)-samples(tail)
    lo = min(samples(30.), l)
    peaks = signal.find_peaks(corr[lo:r], distance=samples(.54))[0] + lo
    pick = sorted(peaks, key=lambda i: -(corr[i]+.05*i/len(mono)))[:5]
    by_peak = sorted((i for i in peaks if i >= l), key=lambda i: -corr[i])[:3]
    result = list(dict.fromkeys(pick+by_peak))
    print(f"{name} | {len(mono)/SR:.3f}s, window {window:.3f}s, silence in last bar {min(4.,(len(mono)-np.flatnonzero(abs(mono)>.017)[-1])/SR):.3f}s")
    for i in result:
        print(f"  {i/SR:9.6f} s {corr[i]:.3f} corr   {20*np.log10(rms[i]/target):+.1f} dB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("tracks", nargs="+")
    parser.add_argument("--window", type=float, default=2.)
    parser.add_argument("--tail", type=float, default=0.)
    parser.add_argument("--offset", type=float, default=0.)
    opts = parser.parse_args()
    for track in opts.tracks:
        find_seams(track, opts.window, opts.tail, offset=opts.offset)
