
#include <avr/pgmspace.h>

// =====================================
// Rhythm Runner - Maker UNO 音樂版
// 使用板載 D8 蜂鳴器
// S = 開始演奏
// X = 停止演奏
// =====================================

const byte BUZZER_PIN = 8;

const byte LED_PINS[] = {
  3, 4, 5, 6, 7,
  9, 10, 11, 12, 13
};

const byte LED_COUNT = 10;

// 主旋律音符頻率（Hz）
// 依原創 music.mp3 整理為單音版本
const unsigned int MELODY[] PROGMEM = {

  523, 659, 784, 659, 1047,
  784, 659, 587, 494, 587,
  784, 880, 988, 880, 784,
  587, 440, 523, 659, 784,

  880, 659, 523, 659, 440,
  523, 698, 659, 587, 523,
  440, 392, 659, 784, 1047,
  988, 784, 659, 784, 880,

  587, 784, 988, 880, 784,
  659, 587, 784, 523, 659,
  880, 784, 659, 523, 659,
  784, 698, 659, 523, 440,

  523, 659, 784, 784, 784,
  1047, 988, 784, 659, 784,
  880, 784, 740, 784, 988,
  1175, 988, 880, 784, 784,

  659, 880, 784, 659, 523,
  659, 784, 880, 698, 880,
  1047, 880, 784, 659, 698,
  698, 1047, 988, 784, 659,

  784, 659, 587, 523, 494,
  587, 784, 988, 880, 784,
  587, 587, 440, 523, 659,
  784, 659, 523, 440, 440,

  698, 440, 523, 698, 659,
  587, 523, 523, 523, 523
};

// 音符總數
const int NOTE_COUNT =
  sizeof(MELODY) / sizeof(MELODY[0]);

// 歌曲總長度：27.5 秒
const unsigned long SONG_MS = 27500UL;

// 每個音符結束前留一點空白
const unsigned long NOTE_GAP_MS = 24UL;

bool playing = false;
bool noteMuted = false;

int lastNote = -1;

unsigned long songStartMs = 0;


// =====================================
// 1. 關閉 LED
// =====================================

void clearLEDs() {

  for (byte i = 0; i < LED_COUNT; i++) {
    digitalWrite(LED_PINS[i], LOW);
  }
}


// =====================================
// 2. 停止音樂
// =====================================

void stopSong() {

  playing = false;
  lastNote = -1;

  noTone(BUZZER_PIN);
  clearLEDs();
}


// =====================================
// 3. 開始音樂
// =====================================

void startSong() {

  noTone(BUZZER_PIN);

  songStartMs = millis();

  playing = true;
  lastNote = -1;
  noteMuted = false;
}


// =====================================
// 4. Arduino 初始化
// =====================================

void setup() {

  Serial.begin(9600);

  pinMode(BUZZER_PIN, OUTPUT);

  for (byte i = 0; i < LED_COUNT; i++) {
    pinMode(LED_PINS[i], OUTPUT);
  }

  stopSong();
}


// =====================================
// 5. 主程式
// =====================================

void loop() {

  // 接收 Processing 指令
  while (Serial.available() > 0) {

    char command = (char)Serial.read();

    if (command == 'S') {
      startSong();
    }

    if (command == 'X') {
      stopSong();
    }
  }

  if (!playing) return;

  unsigned long elapsed =
    millis() - songStartMs;

  // 播放滿 27.5 秒，自動停止
  if (elapsed >= SONG_MS) {
    stopSong();
    return;
  }

  // 根據時間決定目前演奏哪個音符
  int noteIndex =
    (elapsed * (unsigned long)NOTE_COUNT)
    / SONG_MS;

  if (noteIndex >= NOTE_COUNT) {
    noteIndex = NOTE_COUNT - 1;
  }

  // 切換到下一個音符
  if (noteIndex != lastNote) {

    lastNote = noteIndex;
    noteMuted = false;

    unsigned int frequency =
      pgm_read_word(&MELODY[noteIndex]);

    noTone(BUZZER_PIN);

    if (frequency > 0) {
      tone(BUZZER_PIN, frequency);
    }

    // LED 跟著音符流動
    clearLEDs();

    digitalWrite(
      LED_PINS[noteIndex % LED_COUNT],
      HIGH
    );

    digitalWrite(
      LED_PINS[(noteIndex + 1) % LED_COUNT],
      HIGH
    );
  }

  // 音符之間保留短暫間隔
  unsigned long nextNoteAt =
    ((unsigned long)(noteIndex + 1) * SONG_MS)
    / NOTE_COUNT;

  if (!noteMuted &&
      elapsed + NOTE_GAP_MS >= nextNoteAt) {

    noTone(BUZZER_PIN);
    noteMuted = true;
  }
}
