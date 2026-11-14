# Shooting Stars 2026 — Handleiding

Een spel voor de MSX2 van **FONY**.

![Titelscherm](docs/titel.png)

## Waar gaat het over?

Vanuit de ruimte vallen sterren naar beneden. Jij bestuurt een klein ruimteschip dat de sterren opvangt in zijn schaal.
In elk van de **12 levels** krijg je een opdracht: vang een aantal sterren binnen een bepaalde tijd.
Het wordt van level tot level moeilijker: de sterren vallen sneller, golven of zigzaggen naar beneden, er vallen meer sterren tegelijk en er duiken bommen en sterren in andere kleuren op die je juist **niet** moet vangen.

## Systeemeisen

- Een **MSX2**, MSX2+ of MSX turbo R (of een emulator zoals openMSX).
- Het spel draait zowel op **50 Hz (PAL)** als op **60 Hz (NTSC)** en speelt op beide even snel.
- Het spel komt als **cartridge-ROM van 64 KB** (bestand `ShootingStars2026.rom`) en gebruikt de mapper-instelling **ASCII16**. Kies die instelling in je emulator of flash-cartridge als die niet vanzelf wordt herkend.
- Besturing met de **cursortoetsen en spatiebalk** of met een **joystick** in poort 1.
- Geluid komt uit de ingebouwde geluidschip van de MSX; extra geluidskaarten zijn niet nodig.

## Starten

Zet de cartridge in de MSX (of laad de ROM in je emulator) en zet de computer aan.

1. Eerst verschijnt **FONY presents**: het FONY-logo schuift omhoog en daarna verschijnt PRESENTS.
2. Daarna komt het **titelscherm** met een muziekje. Druk op **fire** om te beginnen.

![FONY presents](docs/intro.png)

## Bediening

| Wat | Toetsenbord | Joystick (poort 1) |
|---|---|---|
| Naar links | cursor links | stick naar links |
| Naar rechts | cursor rechts | stick naar rechts |
| Fire (beginnen, doorgaan) | spatiebalk | vuurknop |

Overal waar "PRESS FIRE" staat, druk je op fire. Tijdens de intro kun je met fire direct naar het titelscherm.

## Het spelen

Voor elk level zie je eerst het **opdrachtscherm**. Daar staat welk level het is, hoeveel sterren je moet vangen en hoeveel seconden je hebt.
Daaronder staat een korte uitleg en twee plaatjes: bij **YES** zie je wat je moet vangen, bij **NO** wat je moet laten vallen.
Tijdens dit scherm speelt een korte baslijn. Druk op fire om te starten.

![Opdrachtscherm](docs/opdracht.png)

Tijdens het spel zie je bovenin:

- **TIME**: de resterende tijd in seconden. In de laatste 5 seconden wordt het getal rood en hoor je een tik.
- **STARS**: hoeveel sterren je hebt gevangen van het aantal dat je nodig hebt (bijvoorbeeld 03/10).
- **LIVES**: hoeveel levens je nog hebt. Je begint met 3.

![Spelscherm](docs/spel.png)

### Wat moet je vangen?

- **Gele sterren** tellen mee. Elke goede ster brengt je dichter bij het doel van het level en geeft een "pling".
- **Bommen** en **sterren in een verkeerde kleur** moet je laten vallen. Vang je er een, dan raak je **5 seconden** kwijt en hoor je een buzzer. Bij een bom is het geluid extra lelijk.
- Hoor je een ster fluiten? Dat klinkt lager naarmate hij verder valt. Bij twee sterren tegelijk hoor je twee fluitjes.

Haal je het aantal sterren binnen de tijd, dan is het level gehaald en ga je naar het volgende.
Loopt de tijd af, dan verlies je een leven en probeer je hetzelfde level opnieuw. Ben je al je levens kwijt, dan is het **game over** en begin je weer vooraan.

### De 12 levels

| Level | Wat is er bijzonder? |
|---|---|
| 1 | Sterren vallen recht naar beneden. |
| 2 | De sterren beginnen te golven. |
| 3 | Twee sterren tegelijk. |
| 4 | Bommen! Vang ze niet. |
| 5 | Zigzaggende sterren en bommen. |
| 6 | Alleen **groene** sterren tellen. Andere kleuren kosten tijd. |
| 7 | IJs: je schip glijdt door. Remmen kost tijd, dus denk vooruit. |
| 8 | De sterren worden rood en weer geel. Vang alleen de gele. |
| 9 | Snelle zigzag en bommen. |
| 10 | De sterren wisselen van kleur. Vang ze op het moment dat ze **groen** zijn. |
| 11 | IJs, bommen en hoge snelheid. |
| 12 | De eindtest. |

Een overzicht van alle opdrachtschermen:

![Alle opdrachtschermen](docs/overzicht-opdrachtschermen.png)

En een kijkje in alle levels:

![Alle levels](docs/overzicht-levels.png)

## Gewonnen!

Haal je level 12, dan krijg je een speciaal eindscherm met een ruimteschip, een hoop gevangen sterren en het titelliedje.
Druk op fire om terug te gaan naar het titelscherm.

![Winscherm](docs/winscherm.png)

## Tips

- Blijf in het midden staan als je niet weet waar de volgende ster komt; zo kun je beide kanten op.
- Kijk goed naar de kleur van de ster voordat je eronder gaat staan. Bij de levels met kleuren wisselt hij soms vlak voor je hem vangt.
- In de ijslevels moet je op tijd loslaten: je schip blijft nog even doorglijden.
- Een ster die je mist is niet erg; bommen vangen is erger. Wees dus niet te gretig.
