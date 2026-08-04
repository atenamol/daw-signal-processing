# Phase 4 — Parallel vs. Cascaded Filter Structures: Analysis

## Why This Project Uses a Parallel Structure

The 3-band equalizer in this project sums three independently-filtered versions of the same input signal:

$$y[n] = G_{bass} \cdot y_{bass}[n] + G_{mid} \cdot y_{mid}[n] + G_{treble} \cdot y_{treble}[n]$$

Each of `y_bass`, `y_mid`, and `y_treble` is computed by feeding the *same* input signal through a separate filter and then summing the three outputs with independent gains. This is a **parallel** structure — the three filters never see each other's output, only the shared original input.

This is different from a **cascaded** structure, where filters are chained one after another, each processing the *previous* filter's output:

$$y[n] = H_{treble}\Big(H_{mid}\big(H_{bass}(x[n])\big)\Big)$$

## Why Parallel Was the Right Choice Here

An equalizer's entire purpose is to let the user independently control how much of each frequency band contributes to the final sound — boosting bass without necessarily touching treble, or vice versa. A parallel structure directly supports this: each band's gain ($G_{bass}$, $G_{mid}$, $G_{treble}$) can be adjusted completely independently, because each filter operates on a clean copy of the original signal.

A cascaded structure would not support this design goal. If the treble filter operated on the *output* of the bass filter, then anything the bass filter removed would never reach the treble stage at all — there would be no way to independently boost bass without also affecting what the treble filter can access. Cascading is the right structure when you want filters to build on each other sequentially (like Phase 2's anti-aliasing filter followed by downsampling, where each step must occur after the previous one), not when you want independent, adjustable band controls like an EQ.

## Z-Plane and Stability: Parallel vs Cascaded

For a parallel sum, each filter's stability is independent and can be checked separately, exactly as we did with `zplane` for each of the three filters individually. As long as every individual filter has all poles inside the unit circle, the parallel sum is guaranteed stable too, since stability is preserved under addition of bounded systems.

For a cascaded structure, the poles of the overall system are the union of all the individual filters' poles (multiplying transfer functions in the z-domain corresponds to combining their pole/zero sets). A cascade is stable only if *every* stage in the chain is individually stable — one unstable stage anywhere in the chain would make the entire cascade unstable, since an unbounded signal from an early stage would simply be passed forward and processed (and potentially amplified further) by every later stage.

## Frequency and Time-Domain Behavior

In the frequency domain, a parallel sum's overall response is the sum of the three individual magnitude responses — which is exactly what allowed the `freqz` plot to show three cleanly separated bands (bass, mid, treble) rather than a single combined curve, since each band's contribution can be seen and reasoned about on its own.

In a cascade, the frequency responses would multiply rather than add, meaning that a cascaded EQ built the same way would produce a combined response where each stage narrows or reshapes what the next stage receives — appropriate for tasks like the anti-aliasing filter (where the goal is a single, combined cutoff behavior), but not appropriate for an EQ, where distinct, independently-tunable bands are the entire point.

In the time domain, this project's `impz` plot showed each filter's impulse response decaying to zero independently and relatively quickly (within roughly 100-150 samples). Since the parallel outputs are only summed, not fed into each other, the overall system's impulse response is simply the sum of the three individual impulse responses — there's no compounding or lengthening of the transient response the way there would be in a cascade, where each stage's "ringing" would be filtered again by every subsequent stage.

## Butterworth Filter Characteristics

All three filters in this project are 4th-order Butterworth designs, chosen specifically for their **maximally flat passband response** — meaning the filter introduces no ripple or amplitude variation within the frequencies it's meant to pass, which is important for an EQ, since ripple would create uneven, unpredictable loudness even within the same band. This flatness comes at the cost of a comparatively gradual rolloff outside the passband compared to filters like Chebyshev (which trade passband flatness for a steeper cutoff transition, at the cost of ripple).

The bass filter's H(z) derivation confirmed this directly: its zeros cluster at $z = -1$ (the binomial pattern $1,4,6,4,1$ from $(1+z^{-1})^4$), producing a smooth, monotonic rolloff toward the Nyquist frequency rather than a sharp cutoff with ripple — the defining signature of a Butterworth design.

## Conclusion

The parallel structure used in this project is the correct choice for a 3-band equalizer because it preserves independent control over each frequency band, keeps stability analysis simple (each filter verified individually), and produces an overall frequency response that is simply additive across bands rather than a compounded, sequential transformation. A cascaded structure would be appropriate for a different kind of task — one where each processing stage is meant to build directly on the previous stage's output, like the anti-aliasing filter and downsampling pipeline in Phase 2 — but it would work against the fundamental goal of an equalizer.
