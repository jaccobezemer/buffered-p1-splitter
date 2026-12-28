## Flash

I've made this github repository long time after I created this splitter.
I used PlatformIO and a microUPDI to build and flash.

+ [microUPDI](https://github.com/MCUdude/microUPDI)

The microUPDI is connected to the 6-pin UPDI header J1 on the board.

### With PlatformIO

The project is set up for the microUPDI in [platformio.ini](../platformio.ini). Change `upload_port` to your own COM port if needed, then:

+ build only: `pio run` (or the ✓ button in the PlatformIO toolbar in VS Code)
+ build and flash: `pio run -t upload`

The built firmware is written to `.pio/build/ATmega4809/firmware.hex`.

### Without PlatformIO

To flash [firmware.hex](firmware.hex) directly with avrdude (this is the command PlatformIO uses):

`avrdude -C avrdude.conf -p atmega4809 -c xplainedmini_updi -Pusb -U flash:w:firmware.hex:i`

`avrdude.conf` is the configuration file that comes with avrdude; with PlatformIO it is in `.platformio/packages/tool-avrdude/`.

The firmware runs at 20 MHz on the internal oscillator, which is the factory setting of the ATmega4809, so no fuses need to be changed.
