# Shooting Stars 2026

Een MSX2-spel van **FONY**: vang de vallende sterren met je ruimteschip. 12 levels, elk met een opdracht
(zoveel sterren in zoveel seconden), steeds moeilijker: golvende en zigzaggende sterren, bommen,
sterren in een verkeerde kleur, kleurwisselaars en ijs.

![Spel](docs/spel.png)

- **Spelen:** zie de [handleiding](HANDLEIDING.md).
- **ROM:** `ShootingStars2026.rom` (64 KB, ASCII16-mapper, MSX2 of hoger, 50 en 60 Hz).
- Overzichten: [alle levels](docs/overzicht-levels.png), [alle opdrachtschermen](docs/overzicht-opdrachtschermen.png).

## De ROM bouwen

Nodig:

- Python 3 met de bibliotheek Pillow (`pip install pillow`)
- [sjasmplus](https://github.com/z00m128/sjasmplus) (`sjasmplus.exe` in de hoofdmap van het project)
- Optioneel: openMSX om te testen

```
python build.py
```

Dat maakt `ShootingStars2026.rom`. Het bouwscript maakt eerst de levels-tabel en het titelliedje opnieuw
(uit de map `starsong`) en assembleert daarna de code uit `src/`. De afbeeldingen worden alleen opnieuw
gecomprimeerd als `src/gfx.bin` ontbreekt of als je `python build.py --assets` draait.

In openMSX start je de ROM met bijvoorbeeld:

```
openmsx -machine Panasonic_FS-A1 -cart ShootingStars2026.rom -romtype ASCII16
```

## Mappen

| Map | Inhoud |
|---|---|
| `src/` | Z80-broncode (`main.asm` en modules) en de gegenereerde gegevens |
| `Current/` | Originele afbeeldingen uit de BASIC-versie (achtergronden, logo, FONY) |
| `starsong/` | Titelliedje: speler (`star.asm`), notenschrijver (`make.py`) en `song.inc` |
| `docs/` | Schermafbeeldingen voor de handleiding |
| `.claude/stars-tools/` | Hulpscripts: afbeeldingen comprimeren, levels, lettertype, intro- en winscherm, tests |

Het levelontwerp (snelheden, tijden, regels per level) staat in `.claude/stars-tools/gen_levels.py`.

## Bronnen en dank

- De compressie is gebaseerd op **Pletter** van XL2S Entertainment (een Python-port van de compressor en een Z80-uitpakker);
  zie [NOTICE](NOTICE) voor de licentie van de onderliggende code van Team Bomba.
- De achtergronden, het logo en de oorspronkelijke opzet komen uit de eerdere BASIC-versie van het spel.
