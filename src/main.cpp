// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

#include <Arduino.h>
#include <dsmr.h>

//#define USE_MONITOR                 // uncomment this if you want to use one of the UARTs to monitor during development

#define P1_DR   10 //36  // P1 Data request  
#define P1_LED  16 //20  // Led indicating a received telegram
#define P2_DR   11 // P2 Data request
#define P2_LED  17 //21  // P2 Data request led
#define P3_DR   22 //17  // P3 Data request
#define P3_LED  19 //39  // P3 Data request led
#define P4_DR   23 //18  // P4 Data request
#define P4_LED  18 //38  // P4 Data request led
#define P5_DR   24       // P5 Data request  (PD2, chip pin 22)
#define P5_LED  38       // P5 Data request led (PF4, chip pin 38, PWM via TCB0)

#define GREEN_BRIGHTNESS  16
#define BLUE_BRIGHTNESS   64

P1Reader reader(&Serial,P1_DR);

#define STORE_SIZE  1800   // maximum telegram length including "/", "!" and CRC
#define MAX_AGE_MS  5000   // a stored telegram older than this is not sent on request

const unsigned long blinkTime = 100;  // on time of the green LED after a received telegram

// The last valid telegram, ready to be sent ("/" + data + "!" + CRC + CR LF).
// A port that raises its data request line gets this telegram immediately,
// so it never has to wait for the next telegram from the meter.
char store[STORE_SIZE];
unsigned int storeLen = 0;            // 0 = no telegram stored
unsigned long storedAt = 0;           // millis() when the telegram was stored

// Every output port sends on its own, without blocking, from its own position in store.
// This way the UARTs transmit in parallel and a port can start at any moment.
struct Port {
  UartClass *uart;
  uint8_t dr;                         // data request input
  uint8_t led;                        // data request LED
  bool lastDr;                        // DR level in the previous loop, to detect a new request
  int pos;                            // next byte of store to send, -1 = not sending
};

Port ports[] = {
  { &Serial1, P2_DR, P2_LED, false, -1 },  // UART1: Tx = PC0
  { &Serial2, P3_DR, P3_LED, false, -1 },  // UART2: Tx = PF0
  { &Serial3, P4_DR, P4_LED, false, -1 },  // UART3: Tx = PB0
  { &Serial,  P5_DR, P5_LED, false, -1 },  // UART0: Tx = PA0, its Rx receives the P1 telegram
};
const uint8_t NPORTS = sizeof(ports) / sizeof(ports[0]);

bool greenOn = false;
unsigned long greenOnAt = 0;

// True when no port is sending, so store may be overwritten
static bool allIdle() {
  for (uint8_t i = 0; i < NPORTS; i++)
    if (ports[i].pos >= 0) return false;
  return true;
}

// Copy the telegram from the reader to store. The reader strips "/" at the start
// and keeps "!" + CRC separately, so these are added back here.
static bool storeTelegram() {
  const String &raw = reader.raw();
  const String &crc = reader.rawCRC();
  const unsigned int len = 1 + raw.length() + crc.length();
  if (len > STORE_SIZE) {             // does not fit: rather send nothing than half a telegram
    storeLen = 0;
    return false;
  }
  store[0] = '/';
  memcpy(store + 1, raw.c_str(), raw.length());
  memcpy(store + 1 + raw.length(), crc.c_str(), crc.length());
  storeLen = len;
  storedAt = millis();
  return true;
}

void setup() {
#ifdef USE_MONITOR
  Serial2.begin(115200,SERIAL_8N1);              //  UART2, now used for monitoring
  Serial2.println("Buffered P1 Splitter, Copyright 2022-2024, Jacco Bezemer");
#endif
  pinMode(P1_LED,OUTPUT);
  pinMode(P2_DR,INPUT);
  pinMode(P2_LED,OUTPUT);  
  pinMode(P3_DR,INPUT);
  pinMode(P3_LED,OUTPUT);  
  pinMode(P4_DR,INPUT);
  pinMode(P4_LED,OUTPUT);
  pinMode(P5_DR,INPUT);
  pinMode(P5_LED,OUTPUT);

  //digitalWrite(P1_LED,HIGH);
  analogWrite(P1_LED,GREEN_BRIGHTNESS);
  //digitalWrite(P2_LED,HIGH);
  analogWrite(P2_LED,BLUE_BRIGHTNESS);
  //digitalWrite(P3_LED,HIGH);
  analogWrite(P3_LED,BLUE_BRIGHTNESS);
  //digitalWrite(P4_LED,HIGH);
  analogWrite(P4_LED,BLUE_BRIGHTNESS);
  analogWrite(P5_LED,BLUE_BRIGHTNESS);
  delay(2000);
  digitalWrite(P1_LED,LOW);
  //digitalWrite(P2_LED,LOW);
  //digitalWrite(P3_LED,LOW);
  //digitalWrite(P4_LED,LOW);

  Serial.begin (115200,SERIAL_8N1);  //  UART0: Rx = pin 1,  Telgram receive port, attached to DSMR P1 port receiving telegrams at maximum interval
                                     //  UART0: Tx = pin 0 (PA0), send port for P5
  PORTA_PIN1CTRL |= PORT_INVEN_bm;   //  invert input
  PORTA_PIN0CTRL |= PORT_INVEN_bm;   //  invert output (P5)
  Serial1.begin(115200,SERIAL_8N1);  //  UART1: Tx = pin 14
  PORTC_PIN0CTRL |= PORT_INVEN_bm;   //  invert output
#ifndef USE_MONITOR  
  Serial2.begin(115200,SERIAL_8N1);  //  UART2: Tx = pin 34
  PORTF_PIN0CTRL |= PORT_INVEN_bm;   // invert output
#endif  
  Serial3.begin(115200,SERIAL_8N1);  //  UART3: Tx = pin 8
  PORTB_PIN0CTRL |= PORT_INVEN_bm;   //  invert output

  reader.enable(false);              //  Reads the telegram send by the P1 meter

}

void loop() {
  reader.loop();                          // read the bytes received from the meter

  // 1. New valid telegram from the meter: store it and send it to every port that requests data.
  //    If a port is still sending the previous telegram, wait until it is done (at most ~90 ms),
  //    because store is in use. The reader keeps the new telegram until then.
  if (reader.available() && allIdle()) {
    const bool ok = storeTelegram();
    reader.clear();
    analogWrite(P1_LED, GREEN_BRIGHTNESS);
    greenOn = true;
    greenOnAt = millis();
    if (ok)
      for (uint8_t i = 0; i < NPORTS; i++)
        if (digitalRead(ports[i].dr) == HIGH) ports[i].pos = 0;
  }

  // 2. Data request lines: LED follows DR. A port that raises DR gets the stored telegram at once,
  //    if it is recent enough; otherwise it gets the next telegram from the meter.
  const unsigned long now = millis();
  for (uint8_t i = 0; i < NPORTS; i++) {
    Port &p = ports[i];
    const bool dr = digitalRead(p.dr) == HIGH;
    if (dr) analogWrite(p.led, BLUE_BRIGHTNESS);
    else digitalWrite(p.led, LOW);
    if (dr && !p.lastDr && p.pos < 0 && storeLen > 0 && now - storedAt < MAX_AGE_MS)
      p.pos = 0;
    p.lastDr = dr;
  }

  // 3. Fill the transmit buffer of every sending port without blocking.
  //    A started telegram is always sent completely, also when DR goes low meanwhile.
  for (uint8_t i = 0; i < NPORTS; i++) {
    Port &p = ports[i];
    if (p.pos < 0) continue;
    while ((unsigned int)p.pos < storeLen && p.uart->availableForWrite() > 0)
      p.uart->write(store[p.pos++]);
    if ((unsigned int)p.pos >= storeLen) p.pos = -1;
  }

  // 4. Green LED off again after blinkTime, without waiting
  if (greenOn && millis() - greenOnAt >= blinkTime) {
    digitalWrite(P1_LED, LOW);
    greenOn = false;
  }
}
