# Phase 2 — Listening Analysis: Naive Decimation Aliasing

## What I heard

When comparing `x_naive.wav` against `x_antialiased.wav`, the overall difference is subtle — most of the recording sounds nearly the same between the two versions. But listening more closely, the "sh" sounds in my speech feel slightly blurrier or less crisp in the naive version compared to the anti-aliased one.

## Why this makes sense

Sounds like "sh" are fricatives — consonants produced by forcing air through a narrow constriction, which generates a lot of high-frequency, noise-like energy. Unlike vowels, which concentrate their energy in lower frequencies, fricatives often carry meaningful content up around 4000 Hz and beyond — right around where the anti-aliasing filter's 3800 Hz cutoff sits.

In the naive decimation case, that high-frequency content wasn't filtered out before downsampling to 8000 Hz. Since the new Nyquist frequency is only 4000 Hz, anything above that gets folded back (aliased) into the audible range as distortion, rather than being removed. Fricatives are exactly the kind of sound most likely to have energy in that danger zone, so it tracks that they'd be the first thing to sound "off" — blurrier, less defined — while lower-frequency vowel sounds stay comparatively unaffected.

## Connecting to the spectral analysis

This matches what the FFT overlay plot already showed: the difference between naive and anti-aliased spectra is concentrated in the noise floor and near the ±4000 Hz edges, not in the dominant low-frequency peaks. The "sh" blurriness is essentially the perceptual, audible version of that same high-frequency aliasing artifact — small in overall energy, but noticeable in the specific sounds that actually rely on that frequency range.

<p align="center">
  <img src="Naive vs Anti-Aliased Spectrum Overlay.png" alt="Naive vs Anti-Aliased Spectrum Overlay" width="500">
</p>
