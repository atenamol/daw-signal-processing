# Phase 4 — Listening Analysis: Bass Boost vs Muffled

## What I heard

Listening to `y_bass_boost.wav` and `y_muffled.wav` with `soundsc`, the two configurations sound clearly distinct. Bass Boost sounds fuller and more boosted — the low end is emphasized, but the mix still feels reasonably full and present. Muffled sounds exactly like its name suggests: dull and hollow, like the sound is coming from behind a wall or a closed door, with the crisp/clear detail of the voice and music noticeably suppressed.

## Why this matches the design

This lines up directly with how the two configurations were built. Both settings emphasize the bass band, but they differ sharply in how much of the mid and treble content survives:

- **Bass Boost** uses gains $G_{bass}=2.5$, $G_{mid}=1.0$, $G_{treble}=0.5$ — the mid band is left untouched and treble is only mildly reduced, so the mix keeps enough high-frequency detail to still sound present and full, just with extra low end layered on top.
- **Muffled** uses gains $G_{bass}=2.0$, $G_{mid}=0.1$, $G_{treble}=0.1$ — both mid and treble are pushed down to a small fraction of their original level, leaving almost nothing but bass.

The spectral analysis backs this up directly: Bass Boost's energy splits roughly 68.9% low / 30.2% mid / 0.8% high, while Muffled's splits roughly 89.8% low / 10.1% mid / 0.1% high. Muffled isn't just "more bass" — it's bass with almost everything else stripped away, which is exactly the audible effect of a sound passing through a wall: the wall absorbs high frequencies far more than low ones, so only the low-frequency rumble makes it through clearly. The EQ here is essentially recreating that same physical filtering effect electronically.

## Conclusion

The audible difference between the two settings tracks the numbers exactly: more surviving mid/treble energy in Bass Boost keeps the sound full and present, while the near-total removal of mid/treble in Muffled produces the dull, "through-a-wall" quality by design.
