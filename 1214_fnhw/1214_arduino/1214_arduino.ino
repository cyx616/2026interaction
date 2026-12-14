#include <avr/pgmspace.h>

// =====================================
// Rhythm Runner - Maker UNO 音樂版
// 使用板載 D8 蜂鳴器
// S = 開始演奏
// X = 停止演奏
// P = 暫停 / 繼續
// =====================================

const byte BUZZER_PIN = 8;

// 搖桿接腳
const byte JOY_Y_PIN = A1;
const byte JOY_SW_PIN = 2;

// 音調等級：-5～5
int pitchLevel = 0;

// 音調倍率
float pitchRatio = 1.0;

// 搖桿調整間隔
unsigned long lastPitchAdjustMs = 0;
const unsigned long PITCH_ADJUST_INTERVAL = 250;

// 蜂鳴器播放狀態
unsigned int currentFrequency = 0;
bool toneOutputActive = false;
// 搖桿按鈕去彈跳
int lastButtonReading = HIGH;
int stableButtonState = HIGH;
unsigned long lastButtonChangeMs = 0;
const unsigned long BUTTON_DEBOUNCE_MS = 35;

// 音樂暫停狀態
bool songPaused = false;
unsigned long pausedElapsedMs = 0;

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
  songPaused = false;
  pausedElapsedMs = 0;
  lastNote = -1;
  currentFrequency = 0;
  toneOutputActive = false;

  noTone(BUZZER_PIN);
  clearLEDs();
}


// =====================================
// 2-1. 暫停音樂
// =====================================

void pauseSong() {

  if (!playing || songPaused) return;

  pausedElapsedMs = millis() - songStartMs;
  songPaused = true;

  noTone(BUZZER_PIN);
  toneOutputActive = false;
  clearLEDs();
}


// =====================================
// 2-2. 繼續音樂
// =====================================

void resumeSong() {

  if (!playing || !songPaused) return;

  songStartMs = millis() - pausedElapsedMs;
  songPaused = false;
  lastNote = -1;
}


// =====================================
// 2-3. 搖桿音調調整
// =====================================

void readJoystick() {

  // 上下推動搖桿調整音調
  int yValue = analogRead(JOY_Y_PIN);
  unsigned long now = millis();

  if (now - lastPitchAdjustMs >= PITCH_ADJUST_INTERVAL) {

    bool pitchChanged = false;

    if (yValue < 350 && pitchLevel < 5) {
      pitchLevel++;
      pitchChanged = true;
    }
    else if (yValue > 700 && pitchLevel > -5) {
      pitchLevel--;
      pitchChanged = true;
    }

    if (pitchChanged) {

      lastPitchAdjustMs = now;

      // 每級調整 2%
      pitchRatio = 1.0 + pitchLevel * 0.02;

      Serial.print("PITCH:");
      Serial.println(pitchLevel);
    }
  }

  // 偵測搖桿按鈕，按一下切換暫停 / 繼續
  int reading = digitalRead(JOY_SW_PIN);

  if (reading != lastButtonReading) {
    lastButtonChangeMs = now;
    lastButtonReading = reading;
  }

  if (now - lastButtonChangeMs >= BUTTON_DEBOUNCE_MS) {

    if (reading != stableButtonState) {
      stableButtonState = reading;

      // INPUT_PULLUP：按下時為 LOW
      if (stableButtonState == LOW && playing) {

        if (songPaused) {
          resumeSong();
          Serial.println("RESUME");
        }
        else {
          pauseSong();
          Serial.println("PAUSE");
        }
      }
    }
  }
}

// =====================================
// 3. 開始音樂
// =====================================

void startSong() {

  noTone(BUZZER_PIN);

  songStartMs = millis();

  playing = true;
  songPaused = false;
  pausedElapsedMs = 0;
  lastNote = -1;
  noteMuted = false;
  currentFrequency = 0;
  toneOutputActive = false;
}


// =====================================
// 4. Arduino 初始化
// =====================================

void setup() {

  Serial.begin(9600);

  pinMode(BUZZER_PIN, OUTPUT);
  pinMode(JOY_SW_PIN, INPUT_PULLUP);

  for (byte i = 0; i < LED_COUNT; i++) {
    pinMode(LED_PINS[i], OUTPUT);
  }

  stopSong();
}


// =====================================
// 5. 主程式
// =====================================

void loop() {

  // 讀取搖桿：上下調整音量，按下切換暫停 / 繼續
  readJoystick();

  // 接收 Processing 指令
  while (Serial.available() > 0) {

    char command = (char)Serial.read();

    if (command == 'S') {
      startSong();
    }
    else if (command == 'X') {
      stopSong();
    }
    else if (command == 'P') {
      if (playing && songPaused) {
        resumeSong();
      }
      else if (playing && !songPaused) {
        pauseSong();
      }
    }
  }

  if (!playing || songPaused) return;

  unsigned long elapsed = millis() - songStartMs;

  // 播放滿 27.5 秒，自動停止
  if (elapsed >= SONG_MS) {
    stopSong();
    return;
  }

  // 根據時間決定目前演奏哪個音符
  int noteIndex =
    (elapsed * (unsigned long)NOTE_COUNT) / SONG_MS;

  if (noteIndex >= NOTE_COUNT) {
    noteIndex = NOTE_COUNT - 1;
  }

  // 切換到下一個音符
  if (noteIndex != lastNote) {
  
    lastNote = noteIndex;
    noteMuted = false;
  
    // 讀取原始音符
    currentFrequency = pgm_read_word(&MELODY[noteIndex]);
  
    // 套用搖桿控制的音調倍率
    unsigned int adjustedFrequency =
      currentFrequency * pitchRatio;
  
    // 播放音符
    noTone(BUZZER_PIN);
    tone(BUZZER_PIN, adjustedFrequency);
  
    toneOutputActive = true;
  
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
    ((unsigned long)(noteIndex + 1) * SONG_MS) / NOTE_COUNT;

  if (!noteMuted && elapsed + NOTE_GAP_MS >= nextNoteAt) {
    noteMuted = true;
    noTone(BUZZER_PIN);
    toneOutputActive = false;
  }

}
