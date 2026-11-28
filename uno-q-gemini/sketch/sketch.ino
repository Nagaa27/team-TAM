#include "Arduino_RouterBridge.h"

float process_demo_value(float value) {
  return value;
}

void setup() {
  Bridge.begin();
  Bridge.provide("process_demo_value", process_demo_value);
}

void loop() {
}