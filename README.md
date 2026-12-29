# Buffered P1 Splitter

Device that splits the P1 port into four individually functioning P1 ports (P2, P3, P4 and P5).
It lets four devices read the DSMR P1 port, all at the same time or each at the interval that device needs.
In my case I use this device to connect a HomeWizard P1 meter, an Alfen EV Charger load balancer, a Sessy Meter for a Sessy Battery and a Growatt PV inverter.

## How it works

The splitter keeps the data request line of the meter high, so the meter sends a telegram every second. Every complete telegram with a valid CRC is stored, and the splitter then sends it to the output ports:

+ **Ports that keep their data request line high** receive every new telegram from the meter, once a second.
+ **A port that raises its data request line** immediately receives the stored telegram, so it never has to wait for the next telegram from the meter. This is needed for devices that only request data now and then and expect an answer right away, such as the load balancer of an Alfen EV charger: with a standard splitter it can receive half a telegram or wait too long, and then falls back to a reduced charging current. A stored telegram older than 5 seconds (`MAX_AGE_MS`) is not sent; the port then gets the next telegram from the meter.
+ A port only ever receives complete telegrams, starting with `/`. A telegram that has started is always sent completely.
+ All ports transmit in parallel, so a complete telegram of about 1 kB arrives at every port within about 90 ms at 115200 baud.

The green LED flashes when a valid telegram is received from the meter. The blue LED of each port is on while that port requests data.

## Schematics

![Schema](/media/Schematic_Buffered_P1_Splitter_v3.0.svg?raw=true "Schema")

+ [KiCad project](/hardware/kicad/ "KiCad project") (schematic, PCB and JLCPCB manufacturing files for v3.0)

## PCB images

![PCB top](/media/PCB_top_view.png?raw=true "PCB top")

![PCB bottom](/media/PCB_bottom_view.png?raw=true "PCB bottom")

## Enclosure

![Enclosure](/hardware/behuizing/voorbeeld.png?raw=true "Enclosure")

A 3D-printable wall-mount enclosure for PCB v3.0, designed in OpenSCAD. It consists of a base and a snap-on lid with holes for the LEDs.

+ [Enclosure design and print files](/hardware/behuizing/ "Enclosure") (OpenSCAD source, STL files and assembly instructions in Dutch)

## Libraries Used

+ [Arduino Dutch Smart meter (DSMR) parser](https://github.com/matthijskooijman/arduino-dsmr) (slightly modified)

## License

Copyright 2022-2026 Jacco Bezemer.

+ **Firmware** (everything outside `hardware/`, `media/` and `lib/`): [Mozilla Public License 2.0](/LICENSE)
+ **Hardware** (`hardware/` and `media/`: schematic, PCB, manufacturing files and enclosure): [CERN-OHL-W-2.0](/hardware/LICENSE)
+ **`lib/arduino-dsmr`**: by Matthijs Kooijman, MIT license; `crc16.h` has its own BSD-style license (see the notices in the source files)

Use at your own risk: there is no warranty, see the license texts. Versions before 29 December 2026 were released under the GNU GPLv3.
