#include "hardware/gpio.h"

const int PIN_TX = 0;  // GP0 -> cable verde (pin 8 SP3232)
const int PIN_RX = 1;  // GP1 <- resistencia <- cable blanco (pin 7 SP3232)
uint8_t buf[256];

void setup() {
  Serial.begin(115200);              // USB (la velocidad aqui da igual)
  Serial1.setTX(PIN_TX);
  Serial1.setRX(PIN_RX);
  Serial1.setFIFOSize(1024);
  Serial1.begin(576000);             // velocidad del cabezal
  gpio_set_outover(PIN_TX, GPIO_OVERRIDE_INVERT);  // imita RS-232
  gpio_set_inover(PIN_RX, GPIO_OVERRIDE_INVERT);
}

void loop() {
  int n = Serial.available();
  if (n > 0) { n = Serial.readBytes(buf, min(n, 256)); Serial1.write(buf, n); }
  n = Serial1.available();
  if (n > 0) { n = Serial1.readBytes(buf, min(n, 256)); Serial.write(buf, n); }
}