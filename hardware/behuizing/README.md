# Behuizing Smart DSMR Splitter, 5 poorten (OpenSCAD)

![Behuizing geopend](voorbeeld.png)

Voor print v3.0 (79,9 × 27,7 mm). Buitenmaat 86,1 × 33,9 × 30,4 mm. Nog niet geprint of gepast.

| Bestand | Wat |
|---|---|
| `dsmr_splitter_behuizing.scad` | het ontwerp; alle maten staan bovenin |
| `onderbak.stl`, `deksel.stl` | printklaar, liggen al goed |
| `voorbeeld.png` | afbeelding |

De leds zitten op de soldeerzijde. Daarom ligt de print met de componenten naar de muur en wijst de
soldeerzijde naar het deksel. Met de poorten onder zit P1 rechts en P5 links.

## Eerst nameten

Gatposities, poorten, leds en USB komen uit het KiCad-project. Deze hoogtes staan daar niet in:

| Variabele | Maat | Wat |
|---|---|---|
| `rj_top` | 16,0 mm | soldeerzijde van de print tot bovenkant RJ12-bus; nagemeten bij de P1-zender (zelfde footprint) |
| `usb_hart` | 1,65 mm | componentzijde van de print tot hart USB-C-bus; **aanname** |
| `soldeer` | 4,0 mm | ruimte boven de print; soldeerpunten en schroefkoppen moeten lager zijn |

## Printen

- Geen support nodig. Laaghoogte 0,2 mm, 3 wandlijnen, 15–20 % vulling. PETG heeft de voorkeur.
- Sluit het deksel te strak of te los, verander dan `pas` (nu 0,15 mm per kant).
- `led_vlies = 0.4` maakt de ledgaten dicht met een dun laagje (wit of doorzichtig filament).
- `updi_open = true` maakt een gat in de achterkant bij J1, om te programmeren met het deksel dicht.
- `tekst_draai = 180` zet het opschrift goed als je de kast met de poorten naar boven hangt.

## In elkaar zetten

1. Hang eerst de bak: twee schroeven, horizontaal 40 mm uit elkaar, kop hoogstens 7,5 mm breed en
   4 mm dik. Laat de onderkant van de kop 2,5 mm uit de muur steken.
2. Laat de print met de componenten omlaag in de bak zakken; de RJ12-bussen vallen in de sleuven.
3. Schroef hem vast met 4 zelftappende schroeven M2,3 × 8 mm, kop hoogstens 4,5 mm. Niet langer dan 10 mm.
4. Druk het deksel vast. Openen: schroevendraaier in de inkeping aan de rechterkant.

De klipjes van de RJ12-stekkers wijzen naar de muur; daarvoor is 6 mm extra ruimte (`achter`).

## Exporteren

Open het `.scad`-bestand, kies bij `part` voor `onderbak` of `deksel`, druk op F6 en exporteer als
STL (F7). De keuzes `controle_…` horen een leeg model te geven: dan raakt niets elkaar.
