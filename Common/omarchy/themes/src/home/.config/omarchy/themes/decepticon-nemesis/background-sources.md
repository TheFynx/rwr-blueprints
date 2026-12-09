# Decepticon Nemesis background sources

Ten wallpapers, all generated art supplied for the theme. Both G1 themes ship
the same ten files. Sources are the ~1672x941 PNGs under
`Common/omarchy/themes/src/g1/original-backgrounds/`, which nothing copies.
Each export is Real-ESRGAN x4plus followed by a Lanczos resize to 3840x2160.

The Decepticon six come first in spirit; all ten are shared with the Autobot theme.

| File in `backgrounds/` | Original | Export |
| --- | --- | --- |
| `optimus-steel-and-shadows.jpg` | `Optimus Prime_ Steel and Shadows.png` | 1672x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |
| `grimlock-roars.jpg` | `Grimlock Roars in Mechanical Glory.png` | 1672x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |
| `wheeljack-neon.jpg` | `Wheeljack Neon Armor Portrait.png` | 1672x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |
| `autobots-assemble.jpg` | `Autobots Assemble Beneath the Glowing HQ.png` | 1672x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |
| `megatron-neon-commander.jpg` | `Megatron_ Neon Decepticon Commander.png` | 1672x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |
| `decepticon-armada.jpg` | `Decepticon Armada Beneath Cybertron.png` | 1672x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |
| `starscream-crimson.jpg` | `Starscream’s Crimson Decepticon Portrait.png` | 1670x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |
| `soundwave-tape-deck.jpg` | `Neon Soundwave_ Decepticon Tape Deck.png` | 1672x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |
| `devastator-neon-titan.jpg` | `Devastator_ Neon Construction Titan.png` | 1671x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |
| `unicron-cosmic-ring.jpg` | `Unicron Against the Cosmic Ring.png` | 1672x941, Real-ESRGAN x4plus, Lanczos to 3840x2160 |

Regenerate the exports with `fynx assets upscale --input
Common/omarchy/themes/src/g1/original-backgrounds --output <dir>`. The receipts
it writes make a rerun cheap.

The insignia used by the bar icon, the icon theme and the lock design were
traced from the emblem art supplied for the theme (`Distressed Classic G1
Autobot Emblem.png`, `Weathered Purple Decepticon Emblem.png`, and the clean
transparent copies), converted with potrace, and shipped as
`assets/insignia.svg`.
