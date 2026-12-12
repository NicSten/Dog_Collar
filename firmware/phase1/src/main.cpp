#include <Arduino.h>
#include <bluefruit.h>
#include <nrf_gpio.h>
#include "phases.h"
#include "pins.h"
#include "gatt.h"
#include "command.h"

static BLEService service(SERVICE_UUID);
static BLECharacteristic commandChar(COMMAND_UUID);
static BLECharacteristic batteryChar(BATTERY_UUID);
static Sequencer sequence;
static Output active = Output::Off;
static uint8_t activeIntensity = 0;
static uint8_t percent = 0, lastNotified = 0;
static uint32_t lastSample = 0, lastNotify = 0, lastMotorOff = 0;
static bool connected = false;
// Serialize BLE callbacks and loop state; callbacks run in a separate task.
static SemaphoreHandle_t lock;

static void drive(Output next, uint8_t intensity) {
  if (next == active && (next == Output::Off || intensity == activeIntensity)) return;
  if (active == Output::Motor) { analogWrite(MOTOR_PIN,0); lastMotorOff=millis(); }
  if (active == Output::Tone) noTone(BUZZER_PIN);
  digitalWrite(MOTOR_PIN,LOW);
  digitalWrite(BUZZER_PIN,LOW);
  active=next; activeIntensity=intensity;
  if (next == Output::Motor) analogWrite(MOTOR_PIN,motorDuty(intensity));
  // V1 uses the core's fixed 50% tone duty; intensity zero still disables tone.
  if (next == Output::Tone) tone(BUZZER_PIN,TONE_HZ);
}
static void stopAll() { sequence.stop(); drive(Output::Off,0); }
static uint16_t readBatteryMv() {
  uint32_t sum=0;
  for (unsigned i=0;i<8;++i) sum+=analogRead(PIN_VBAT);
  return uint16_t((sum/8.0f)*3600.0f/4095.0f*BAT_DIVIDER+0.5f);
}
static void onWrite(uint16_t, BLECharacteristic*, uint8_t* data, uint16_t len) {
  Command c;
  if (!parseCommand(data,len,c)) {
#if BENCH_LOG
    Serial.println("Invalid command ignored");
#endif
    return;
  }
  xSemaphoreTake(lock,portMAX_DELAY);
  if (connected) {
    stopAll();
    sequence.begin(c,millis());
    drive(sequence.output(millis()),c.intensity);
  }
  xSemaphoreGive(lock);
}
static void onConnect(uint16_t handle) {
  xSemaphoreTake(lock,portMAX_DELAY);
  stopAll(); connected=true; lastNotify=millis(); lastNotified=percent;
  xSemaphoreGive(lock);
  BLEConnection* conn=Bluefruit.Connection(handle);
  if(conn) conn->requestConnectionParameter(80,0,400);
}
static void onDisconnect(uint16_t,uint8_t) {
  xSemaphoreTake(lock,portMAX_DELAY);
  connected=false; stopAll();
  xSemaphoreGive(lock);
}
void setup() {
  pinMode(MOTOR_PIN,OUTPUT); digitalWrite(MOTOR_PIN,LOW);
  pinMode(BUZZER_PIN,OUTPUT); digitalWrite(BUZZER_PIN,LOW);
  // Raw Nordic pin numbers, not Arduino digital pin indices.
  nrf_gpio_pin_clear(14); nrf_gpio_cfg_output(14);
  nrf_gpio_pin_clear(13); nrf_gpio_cfg_output(13);
  analogReference(AR_DEFAULT); analogReadResolution(12);
#if BENCH_LOG
  Serial.begin(115200);
#endif
  lock=xSemaphoreCreateMutex();
  if (!lock) { for(;;) { delay(1000); } }
  percent=batteryPercent(readBatteryMv());
  Bluefruit.begin(1,0);
  Bluefruit.autoConnLed(false);
  Bluefruit.setName("DogCollar");
  Bluefruit.Periph.setConnectCallback(onConnect);
  Bluefruit.Periph.setDisconnectCallback(onDisconnect);
  service.begin();
  commandChar.setProperties(CHR_PROPS_WRITE);
  commandChar.setPermission(SECMODE_NO_ACCESS,SECMODE_OPEN);
  commandChar.setMaxLen(3);
  commandChar.setWriteCallback(onWrite);
  commandChar.begin();
  batteryChar.setProperties(CHR_PROPS_READ | CHR_PROPS_NOTIFY);
  batteryChar.setPermission(SECMODE_OPEN,SECMODE_NO_ACCESS);
  batteryChar.setFixedLen(1);
  batteryChar.begin();
  batteryChar.write8(percent);
  Bluefruit.Advertising.addFlags(BLE_GAP_ADV_FLAGS_LE_ONLY_GENERAL_DISC_MODE);
  Bluefruit.Advertising.addService(service);
  Bluefruit.ScanResponse.addName();
  Bluefruit.Advertising.restartOnDisconnect(true);
  Bluefruit.Advertising.setInterval(160,1600);
  Bluefruit.Advertising.setFastTimeout(30);
  Bluefruit.Advertising.start(0);
}
void loop() {
  xSemaphoreTake(lock,portMAX_DELAY);
  const uint32_t now=millis();
  if (sequence.finished(now)) stopAll();
  else drive(sequence.output(now),sequence.cmd.intensity);
  if (active==Output::Off && sequence.finished(now) && now-lastMotorOff>=1000 && now-lastSample>=5000) {
    lastSample=now;
    percent=batteryPercent(readBatteryMv());
    batteryChar.write8(percent);
    int change=int(percent)-int(lastNotified);
    if (connected && (now-lastNotify>=60000 || change>=2 || change<=-2)) {
      if (batteryChar.notify8(percent)) { lastNotify=now; lastNotified=percent; }
    }
#if BENCH_LOG
    Serial.print("Battery %: "); Serial.println(percent);
#endif
  }
  xSemaphoreGive(lock);
  // Yield to FreeRTOS; no blocking actuator delays.
  delay(active==Output::Off ? 10 : 5);
}
