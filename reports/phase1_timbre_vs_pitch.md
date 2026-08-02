# Phase 1 — Why Do the Three Signals Sound Different at the Same 440 Hz?

## Pitch is fixed, but that's not the whole story

All three signals (a, b, c) share the same fundamental frequency, f0 = 440 Hz, so they're all perceived as the same musical note (A4) — pitch is determined by the fundamental, and that doesn't change across the three cases. But if pitch is identical, why don't they sound identical too? Because sound isn't just "one frequency" — it's a combination of frequencies, and that combination is what changes here.

## Where the harmonics come from

Recall from the Fourier series derivation that the triangular wave only contains **odd** harmonics (k = 1,3,5,7,...), each decaying in amplitude by 1/k². Cases (a), (b), and (c) aren't three unrelated signals — they're the *same* series, just truncated at different points:

- (a) keeps only k=1
- (b) keeps k=1 through 9
- (c) keeps k=1 through 99

So the differences between them are really differences in *how much of the true harmonic series is present*, which is why they sound like a progression rather than three random tones.

## What changes: energy distribution

Any periodic sound can be broken down into a sum of sine waves at different frequencies. The signal's total energy gets spread across these components, and it's the *pattern* of that spread — not any single frequency — that your ear perceives as **timbre**.

- **Case (a)**: 100% of the energy sits at 440 Hz. Nothing else to detect, so it sounds as pure and flat as a tone can be — like a whistle or tuning fork.
- **Case (b)**: energy is now split across the fundamental and 4 more harmonics. The sound picks up texture and brightness.
- **Case (c)**: energy is spread across many harmonics, closely matching the real triangle wave's spectral shape — the sound is fuller and buzzier, closer to a classic synth tone.

The 1/k² decay controls how fast that spread falls off. A slower decay keeps more energy in the higher harmonics (brighter/harsher sound); a faster decay keeps most energy near the fundamental (closer to a pure tone). This overall energy pattern is called the **spectral envelope**, and it's what your ear actually reads as sound quality.

## A familiar analogy: violin vs. flute

A violin and a flute can both play A4 — same pitch, same note on paper — but you can tell them apart instantly by ear. That's because their harmonic energy distributions are completely different, even with identical fundamentals. This is exactly what's happening with signals (a), (b), and (c): each one is like a different "instrument" playing the same note, distinguished only by how energy is distributed across harmonics above the fundamental.

## Conclusion

Pitch depends on *where* the fundamental frequency sits — and since f0 = 440 Hz is fixed for all three signals, the perceived note never changes. Timbre depends on *how energy is distributed* across the harmonics built on top of that fundamental — and since (a), (b), and (c) each include a different amount of the harmonic series, their energy distributions differ, and so does their sound. Same note, different color — driven entirely by how much of the Fourier series each signal carries.