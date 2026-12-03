# Shooting Stars 2026

An MSX2 game by **FONY**: catch the falling stars with your spacecraft. 21 levels, each with a mission
(so many stars in so many seconds), getting harder all the time: waving and zigzagging stars, bombs,
stars of the wrong colour, colour changers and ice.

## Links

- [The story of the game, with both versions playable](https://www.arnauddeklerk.com/blog/ShootingStars.html) (blog on arnauddeklerk.com)
- [Play Shooting Stars 2026 on file-hunter.com](https://www.file-hunter.com/Homebrew/?id=shootingstars2026)
- [Video: the whole game played to the end](https://www.youtube.com/watch?v=_Eh8K8l0-Hc) (YouTube; played by a computer bot in openMSX)

**Current version: v1.01**

Changes in v1.01:

- Fixed: the FONY intro and the title screen could appear mirrored when the machine's RAM did not start out empty.
- Fixed: on the win screen the pile of stars could show wrong colours during the first seconds.
- Level 13 is now 45 stars in 45 seconds (was 48 in 38).

![Gameplay](docs/gameplay.png)

- **Playing:** see the [manual](MANUAL.md).
- **ROM:** `ShootingStars2026.rom` (64 KB, ASCII16 mapper, MSX2 or better, 50 and 60 Hz).
- Overviews: [all levels](docs/overview-levels.png), [all mission screens](docs/overview-mission-screens.png).

## Building the ROM

You need:

- Python 3 with the Pillow library (`pip install pillow`)
- [sjasmplus](https://github.com/z00m128/sjasmplus) (`sjasmplus.exe` in the project root)
- Optional: openMSX for testing

```
python build.py
```

This produces `ShootingStars2026.rom`. The build script first regenerates the level table and the title and win tunes
(from the `longsong` and `winsong` folders) and then assembles the code in `src/`. The pictures are only recompressed
when `src/gfx.bin` is missing or when you run `python build.py --assets`.

To run the ROM in openMSX, for example:

```
openmsx -machine Panasonic_FS-A1 -cart ShootingStars2026.rom -romtype ASCII16
```

## Folders

| Folder | Contents |
|---|---|
| `src/` | Z80 source code (`main.asm` and modules) and the generated data |
| `Current/` | Original pictures from the BASIC version (backgrounds, logo, FONY) |
| `starsong/` | The original tune "Star Run": the replay routine (`star.asm`), note writer (`make.py`) and `song.inc`. The game's player is built from `star.asm` |
| `introsong/` | Four looping title-tune versions with a fast arpeggio (version 1 is used in the game) and a small test ROM to listen to them |
| `longsong/` | Four longer looping versions of the title tune (repeat in another key or mode) and a 32 KB test ROM to listen to them; version 2 (repeat a semitone higher) is the title tune of the game |
| `winsong/` | Win tune: generator for four candidate versions (version 2, "intro style", is used in the game) and a small test ROM to listen to them |
| `docs/` | Screenshots used in the manual |
| `.claude/stars-tools/` | Helper scripts: picture compression, levels, font, intro and win screen, tests |

The level design (speeds, times, rules per level) lives in `.claude/stars-tools/gen_levels.py`.

## Credits

- The picture compression is **ZX0** by Einar Saukas (BSD 3-Clause; the compressor is the Python port by Orlof in `.claude/stars-tools/zx0`, its license
  is in `LICENSE.txt` there), with a Z80 unpacker written after his decoder. Earlier versions used **Pletter** by XL2S Entertainment;
  see [NOTICE](NOTICE) for the license of that code by Team Bomba.
- The backgrounds, the logo and the original idea come from the earlier BASIC version of the game.
