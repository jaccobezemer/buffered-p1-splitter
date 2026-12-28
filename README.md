# Smart DSMR P1 Splitter - 5 ports

Device that splits the P1 port into four individually functioning P1 ports (P2, P3, P4 and P5).
It lets four devices read the DSMR P1 port, all at the same time or each at the interval that device needs.
In my case I use this device to connect a HomeWizard P1 meter, an Alfen EV Charger load balancer, a Sessy Meter for a Sessy Battery and a Growatt PV inverter.

Each output port has its own data request line and its own blue LED that lights up while that port requests data. The green LED lights up when a telegram is received from the meter.

## Schematics

![Schema](/media/Schematic_Smart_DSMR_Splitter_v3.0.svg?raw=true "Schema")

+ [KiCad project](/hardware/kicad/ "KiCad project") (schematic, PCB and JLCPCB manufacturing files for v3.0)

## PCB images

![PCB top](/media/PCB_top_view.png?raw=true "PCB top")

![PCB bottom](/media/PCB_bottom_view.png?raw=true "PCB bottom")

## Enclosure

![Enclosure](/hardware/behuizing/voorbeeld.png?raw=true "Enclosure")

A 3D-printable wall-mount enclosure for PCB v3.0, designed in OpenSCAD. It consists of a base and a snap-on lid with holes for the LEDs. It has not been printed or test-fitted yet.

+ [Enclosure design and print files](/hardware/behuizing/ "Enclosure") (OpenSCAD source, STL files and assembly instructions in Dutch)

## Libraries Used

+ [Arduino Dutch Smart meter (DSMR) parser](https://github.com/matthijskooijman/arduino-dsmr) (slightly modified)

## License

All of the code in this project is licensed under the GNU General Public License v3.0 (GNU GPLv3) license.
