import processing.serial.*;
import java.util.ArrayList;

// ======================================
// Rhythm Runner 2.1
// 洞穴音樂跑酷 - 歌曲時間同步版
//
// Enter：開始或重新挑戰
// Space / ↑：跳躍
// 搖桿上下：調整蜂鳴器音量
// 搖桿按鈕 / P：暫停或繼續
//
// 遊戲前進進度依照音樂播放時間
// 音樂：data/music.mp3
// ======================================

// ---------- 音樂 ----------
Serial makerPort;
boolean makerReady = false;
int buzzerVolume = 5;

// Arduino 音樂長度：27.5 秒
float songSeconds = 27.5;
float playedSeconds = 0;

// Processing 遊戲計時
int gameStartMs = 0;
int lastTickMs = 0;


// ---------- 遊戲狀態 ----------
// 0 = 準備
// 1 = 遊戲中
// 2 = 失敗
// 3 = 過關
// 4 = 暫停
int state = 0;

// ---------- 世界 ----------
float worldW = 3400;
float cameraX = 0;

// ---------- 玩家 ----------
float startX = 120;
float playerX = 120;
float playerY = 428;
float playerW = 30;
float playerH = 42;

float vy = 0;
float gravity = 0.55;
float jumpPower = -11.5;

boolean onGround = true;
boolean jumpHeld = false;

// ---------- 分數 ----------
int score = 0;
int coinCount = 0;

// ---------- 終點 ----------
float exitX = 3230;
float exitY = 395;

// ---------- 地圖 ----------
ArrayList<Solid> solids = new ArrayList<Solid>();
ArrayList<Coin> coins = new ArrayList<Coin>();
ArrayList<Spike> spikes = new ArrayList<Spike>();


// ======================================
// 1. 初始化
// ======================================
void setup() {

  size(960, 540);
  frameRate(60);

  PFont font =
    createFont("Microsoft JhengHei", 24, true);

  textFont(font);
  textAlign(CENTER, CENTER);

  buildLevel();
  resetPlayer();

  connectMaker();
}

// 連線 Maker UNO
void connectMaker() {

  String[] ports = Serial.list();
  printArray(ports);

  if (ports.length == 0) {
    println("找不到 COM 埠");
    return;
  }

  Object selected =
    javax.swing.JOptionPane.showInputDialog(
      null,
      "請選擇 Maker UNO 的 COM 埠",
      "Arduino 連線",
      javax.swing.JOptionPane.QUESTION_MESSAGE,
      null,
      ports,
      ports[0]
    );

  if (selected == null) return;

  try {

    makerPort = new Serial(
      this,
      selected.toString(),
      9600
    );

    // 接收 Arduino 傳回的音量與暫停狀態
    makerPort.bufferUntil('\n');

    // 等待 Maker UNO 連線後重啟
    delay(2000);

    makerPort.write('X');
    makerReady = true;

    println("Maker UNO 連線成功！");

  } catch (RuntimeException e) {

    makerReady = false;
    println("連線失敗：" + e.getMessage());
  }
}



// 接收 Maker UNO 傳來的搖桿訊息
void serialEvent(Serial port) {

  String message = port.readStringUntil('\n');
  if (message == null) return;

  message = trim(message);

  if (message.equals("PAUSE")) {
    if (state == 1) {
      playedSeconds = constrain(
        (millis() - gameStartMs) / 1000.0,
        0,
        songSeconds
      );
      state = 4;
      println("搖桿暫停遊戲");
    }
  }
  else if (message.equals("RESUME")) {
    if (state == 4) {
      gameStartMs = millis() - int(playedSeconds * 1000);
      lastTickMs = millis();
      state = 1;
      println("搖桿繼續遊戲");
    }
  }
  else if (message.startsWith("VOL:")) {
    buzzerVolume = int(message.substring(4));
    buzzerVolume = constrain(buzzerVolume, 0, 10);
  }
}


// ======================================
// 2. 主畫面
// ======================================

void draw() {

  if (state == 1) {
    updateGame();
  }

  drawBackground();

  pushMatrix();
  translate(-cameraX, 0);

  drawWorld();
  drawPlayer();

  popMatrix();

  drawHUD();


  if (state == 0) {

    if (makerReady) {

      drawMessage(
        "洞穴音樂跑酷",
        "按 Enter 開始遊戲",
        "音樂由 Maker UNO 播放"
      );

    } else {

      drawMessage(
        "尚未連接 Maker UNO",
        "請確認 USB 與 COM 埠",
        "連接後重新執行 Processing"
      );
    }
  }

  else if (state == 2) {
    drawMessage(
      "挑戰失敗",
      "碰到障礙或未能抵達終點",
      "按 Enter 重新挑戰"
    );
  }

  else if (state == 3) {
    drawMessage(
      "恭喜過關！",
      "歌曲結束，成功抵達出口！",
      "按 Enter 再玩一次"
    );
  }

  else if (state == 4) {
    drawMessage(
      "遊戲暫停",
      "按下搖桿或 P 繼續",
      "上下推動搖桿可以調整蜂鳴器音量"
    );
  }
}


// ======================================
// 3. 建立關卡
// ======================================

void buildLevel() {

  solids.clear();
  coins.clear();
  spikes.clear();

  // 第一區：入口與上坡
  addSolid(0, 470, 700, 100);

  addSolid(700, 440, 70, 130);
  addSolid(770, 410, 70, 160);
  addSolid(840, 380, 70, 190);

  addSolid(910, 350, 250, 220);

  // 下坡
  addSolid(1160, 380, 70, 190);
  addSolid(1230, 410, 70, 160);
  addSolid(1300, 440, 70, 130);

  addSolid(1370, 470, 330, 100);

  // 第一個坑洞：1700～1770
  addSolid(1770, 470, 210, 100);

  // 第二區：上坡
  addSolid(1980, 440, 70, 130);
  addSolid(2050, 410, 70, 160);
  addSolid(2120, 380, 70, 190);

  addSolid(2190, 350, 200, 220);

  // 第二區下坡
  addSolid(2390, 380, 70, 190);
  addSolid(2460, 410, 70, 160);
  addSolid(2530, 440, 70, 130);

  addSolid(2600, 470, 280, 100);

  // 第二個坑洞：2880～2950
  addSolid(2950, 470, 450, 100);


  // ---------- 金幣 ----------

  addCoinRow(220, 430, 5, 38);

  addCoin(735, 400);
  addCoin(805, 370);
  addCoin(875, 340);

  addCoinRow(960, 310, 4, 42);

  addCoin(1195, 340);
  addCoin(1265, 370);
  addCoin(1335, 400);

  addCoinRow(1390, 430, 3, 38);

  addCoinRow(1810, 430, 3, 40);

  addCoin(2015, 400);
  addCoin(2085, 370);
  addCoin(2155, 340);

  addCoinRow(2230, 310, 3, 42);

  addCoin(2425, 340);
  addCoin(2495, 370);
  addCoin(2565, 400);

  addCoin(2625, 430);
  addCoin(2655, 430);

  addCoinRow(3020, 430, 4, 42);


  // ---------- 少量尖刺 ----------

  addSpike(1510, 446, 28, 24);
  addSpike(2700, 446, 28, 24);
}


// ======================================
// 4. 重設玩家
// ======================================

void resetPlayer() {

  playerX = startX;
  playerY = 428;

  vy = 0;
  onGround = true;
  jumpHeld = false;

  cameraX = 0;
  score = 0;
  coinCount = 0;
  playedSeconds = 0;

  for (Coin c : coins) {
    c.collected = false;
  }
}


// ======================================
// 5. 開始遊戲
// ======================================

void startGame() {

  if (!makerReady || makerPort == null) {
    println("請先連接 Maker UNO");
    return;
  }

  resetPlayer();
  state = 1;

  // 通知 Maker UNO 播放音樂
  makerPort.write('S');

  // Processing 開始計時
  gameStartMs = millis();
  lastTickMs = gameStartMs;

  println("遊戲與 Maker UNO 音樂開始！");
}


// ======================================
// 6. 更新遊戲（音樂同步核心）
// ======================================

void updateGame() {

  int now = millis();

  float timeStep = constrain(
    (now - lastTickMs) / 16.6667,
    0.5,
    2.5
  );

  lastTickMs = now;

  // 使用 Processing 計時器
  playedSeconds = constrain(
    (now - gameStartMs) / 1000.0,
    0,
    songSeconds
  );

  boolean songFinished =
    playedSeconds >= songSeconds;

  float progress = constrain(
    playedSeconds / songSeconds,
    0,
    1
  );

  // 角色跟隨時間進度前進
  float finalPlayerX =
    exitX - playerW + 8;

  float targetX = lerp(
    startX,
    finalPlayerX,
    progress
  );

  float moveDistance =
    max(0, targetX - playerX);

  moveHorizontal(moveDistance);

  // 重力與跳躍
  vy += gravity * timeStep;
  vy = min(vy, 12);

  moveVertical(vy * timeStep);

  // 長按空白鍵連跳
  if (jumpHeld && onGround) {
    vy = jumpPower;
    onGround = false;
  }

  // 收集金幣
  for (Coin c : coins) {

    if (c.collected) continue;

    if (rectHit(
      playerX, playerY,
      playerW, playerH,
      c.x - 11, c.y - 11,
      22, 22
    )) {

      c.collected = true;
      coinCount++;
    }
  }

  // 尖刺碰撞
  for (Spike s : spikes) {

    if (rectHit(
      playerX + 4,
      playerY + 3,
      playerW - 8,
      playerH - 6,
      s.x + 4,
      s.y + 5,
      s.w - 8,
      s.h - 5
    )) {

      endGame(false);
      return;
    }
  }

  // 掉進坑洞
  if (playerY > height + 100) {
    endGame(false);
    return;
  }

  // 計分
  score =
    int(max(0, playerX - startX) / 8)
    + coinCount * 100;

  // 鏡頭跟隨
  float targetCamera =
    playerX - width * 0.34;

  cameraX = lerp(
    cameraX,
    targetCamera,
    0.12
  );

  cameraX = constrain(
    cameraX,
    0,
    worldW - width
  );

  // 歌曲結束，判定通關
  if (songFinished) {

    if (playerX + playerW >= exitX - 12) {
      endGame(true);
    } else {
      endGame(false);
    }
  }
}

// ======================================
// 金幣按鍵收集判定
// ======================================

void tryCollectCoin(char pressedKey) {

  for (Coin c : coins) {

    if (c.collected) continue;

    // 判斷玩家是否碰到金幣
    if (rectHit(
      playerX, playerY,
      playerW, playerH,
      c.x - 11, c.y - 11,
      22, 22
    )) {

      // 按下正確按鍵
      if (pressedKey == c.requiredKey) {

        c.collected = true;
        coinCount++;

        println("成功收集金幣！ +100 分");
      }

      // 一次只判定一枚金幣
      return;
    }
  }
}


// ======================================
// 7. 水平移動與自動登階
// ======================================

void moveHorizontal(float amount) {

  if (amount <= 0) return;

  int steps = ceil(amount);
  float stepAmount = amount / steps;

  for (int i = 0; i < steps; i++) {

    float oldX = playerX;
    float oldY = playerY;

    playerX += stepAmount;

    if (collidesSolid(
      playerX, playerY,
      playerW, playerH
    )) {

      boolean stepped = false;

      // 站在地面時才自動登階
      if (onGround && vy >= 0) {

        for (int h = 1; h <= 32; h++) {

          playerY = oldY - h;

          if (!collidesSolid(
            playerX, playerY,
            playerW, playerH
          )) {

            stepped = true;
            vy = 0;
            break;
          }
        }
      }

      if (!stepped) {

        playerX = oldX;
        playerY = oldY;
        break;
      }
    }
  }
}


// ======================================
// 8. 垂直移動
// ======================================

void moveVertical(float amount) {

  onGround = false;

  int steps = ceil(abs(amount));

  if (steps == 0) return;

  float stepAmount = amount / steps;

  for (int i = 0; i < steps; i++) {

    playerY += stepAmount;

    if (collidesSolid(
      playerX, playerY,
      playerW, playerH
    )) {

      playerY -= stepAmount;

      if (stepAmount > 0) {
        onGround = true;
      }

      vy = 0;
      break;
    }
  }
}


// ======================================
// 9. 碰撞判斷
// ======================================

boolean collidesSolid(
  float x, float y,
  float w, float h
) {

  for (Solid s : solids) {

    if (rectHit(
      x, y, w, h,
      s.x, s.y, s.w, s.h
    )) {
      return true;
    }
  }

  return false;
}


boolean rectHit(
  float ax, float ay,
  float aw, float ah,
  float bx, float by,
  float bw, float bh
) {

  return ax < bx + bw &&
         ax + aw > bx &&
         ay < by + bh &&
         ay + ah > by;
}


// ======================================
// 10. 洞穴背景
// ======================================

void drawBackground() {

  noStroke();

  // 洞穴漸層背景
  for (int y = 0; y < height; y += 6) {

    // 計算目前畫面高度比例
    float t = float(y) / height;

    // 根據高度比例混合兩種背景顏色
    fill(lerpColor(
      #101D2D,
      #315365,
      t
    ));

    rect(0, y, width, 6);
  }

  // 遠景：不規則岩壁
  for (int i = -1; i < 10; i++) {

    float x = i * 150 -
      (cameraX * 0.18 % 150);

    float top = 210 + (i % 4) * 25;

    fill(#294555, 170);

    beginShape();
    vertex(x, height);
    vertex(x, top + 35);
    vertex(x + 30, top);
    vertex(x + 80, top + 15);
    vertex(x + 150, top + 50);
    vertex(x + 150, height);
    endShape(CLOSE);
  }

  // 洞穴頂部
  fill(#0E1C2B);
  rect(0, 0, width, 28);

  // 不同長度的鐘乳石
  for (int i = -1; i < 15; i++) {

    float x = i * 80 -
      (cameraX * 0.10 % 80);

    float length = 35 + (i % 4) * 18;

    fill(#253F50);

    triangle(
      x, 18,
      x + 60, 18,
      x + 28, length + 28
    );
  }

  // 遠處發光的洞穴水晶
  for (int i = 0; i < 10; i++) {

    float x = i * 135 + 45 -
      (cameraX * 0.10 % 135);

    float y = 240 + (i % 3) * 42;

    float glow =
      80 + 45 * sin(frameCount * 0.04 + i);

    fill(100, 220, 225, glow * 0.25);
    ellipse(x, y, 30, 30);

    fill(125, 235, 230, glow);

    triangle(
      x, y - 11,
      x - 6, y + 5,
      x + 6, y + 5
    );
  }

  // 飄動微光
  for (int i = 0; i < 22; i++) {

    float x = i * 70 -
      (cameraX * 0.08 % 70);

    float y =
      90 + (i * 47 % 260) +
      sin(frameCount * 0.025 + i) * 6;

    fill(150, 235, 230, 90);

    ellipse(x, y, 3, 3);
  }
}


// ======================================
// 11. 繪製世界
// ======================================

void drawWorld() {
  drawSolids();
  drawCoins();
  drawSpikes();
  drawExitDoor();
}


// ======================================
// 12. 石頭平台
// ======================================

void drawSolids() {

  noStroke();

  for (Solid s : solids) {

    // 石頭主體
    fill(#52687A);
    rect(s.x, s.y, s.w, s.h);

    // 頂部岩層
    fill(#8FA9B4);
    rect(s.x, s.y, s.w, 8);

    // 岩石側面陰影
    fill(#344B5E, 90);
    rect(
      s.x,
      s.y + 8,
      s.w,
      s.h - 8
    );

    // 石磚裂縫與紋理
    for (int row = 0;
         row < s.h / 25; row++) {

      for (int col = 0;
           col < s.w / 36; col++) {

        float tx =
          s.x + col * 36 +
          (row % 2) * 12;

        float ty = s.y + 16 + row * 25;

        fill(#8296A7, 65);

        rect(tx + 4, ty, 22, 3);

        fill(#243B50, 60);

        rect(tx + 26, ty + 3, 2, 10);
      }
    }

    // 少量苔蘚點綴
    for (int i = 0; i < s.w; i += 54) {

      fill(#78A995, 140);

      rect(
        s.x + i + 8,
        s.y - 2,
        16, 4
      );
    }
  }
}


// ======================================
// 13. 金幣
// ======================================

void drawCoins() {

  noStroke();

  for (Coin c : coins) {

    if (c.collected) continue;

    float floatY =
      c.y + sin(
        frameCount * 0.09 +
        c.x * 0.01
      ) * 3;

    // 模擬金幣旋轉
    float coinW =
      8 + 14 * abs(
        cos(frameCount * 0.06 + c.x)
      );

    // 柔和光暈
    fill(255, 210, 95, 35);
    ellipse(c.x, floatY, 35, 35);

    // 金幣外圈
    fill(#DA9D36);
    ellipse(c.x, floatY, coinW + 3, 23);

    // 金幣內圈
    fill(#FFE17C);
    ellipse(c.x, floatY, coinW, 19);

    // 反光
    fill(255, 245, 175, 190);
    ellipse(
      c.x - coinW * 0.12,
      floatY - 4,
      max(2, coinW * 0.2),
      6
    );
    // 顯示金幣指定按鍵
    fill(255);
    textSize(14);
    textAlign(CENTER, CENTER);
    text(c.requiredKey, c.x, floatY - 25);
  }
}


// ======================================
// 14. 尖刺
// ======================================

void drawSpikes() {

  noStroke();

  for (Spike s : spikes) {

    fill(#C5ECE9);

    triangle(
      s.x, s.y + s.h,
      s.x + s.w/2, s.y,
      s.x + s.w, s.y + s.h
    );

    fill(255, 100);

    triangle(
      s.x + 6, s.y + s.h,
      s.x + s.w/2, s.y + 7,
      s.x + s.w - 6, s.y + s.h
    );
  }
}


// ======================================
// 15. 終點門
// ======================================

void drawExitDoor() {

  noStroke();

  fill(#5A416F);
  rect(exitX, exitY, 42, 75, 6);

  fill(#9772AE);
  rect(
    exitX + 6,
    exitY + 8,
    30, 60, 6
  );

  fill(#FFDC86);

  ellipse(
    exitX + 31,
    exitY + 38,
    7, 7
  );

  fill(255);
  textSize(18);

  text(
    "出口",
    exitX + 21,
    exitY - 20
  );
}


// ======================================
// 16. 像素角色
// ======================================

void drawPlayer() {

  float x = playerX;
  float y = playerY;

  noStroke();

  // 頭髮
  fill(#243A59);
  rect(x + 6, y, 18, 8);

  // 臉
  fill(#FFE1CD);
  rect(x + 5, y + 8, 20, 14);

  // 眼睛
  fill(#18293F);
  rect(x + 9, y + 13, 3, 3);
  rect(x + 18, y + 13, 3, 3);

  // 身體
  fill(#63B3C7);
  rect(x + 3, y + 22, 24, 14);

  // 手
  fill(#FFE1CD);
  rect(x, y + 23, 4, 10);
  rect(x + 27, y + 23, 4, 10);

  // 跑步動畫
  fill(#35597A);

  if (state == 1 &&
      onGround &&
      frameCount / 7 % 2 == 0) {

    rect(x + 4, y + 36, 8, 8);
    rect(x + 18, y + 34, 8, 10);

  } else {

    rect(x + 6, y + 36, 8, 8);
    rect(x + 16, y + 36, 8, 8);
  }
}


// ======================================
// 17. 分數、金幣、音樂時間
// ======================================

void drawHUD() {

  fill(255);
  textSize(22);

  textAlign(LEFT, CENTER);

  text("分數：" + score, 24, 30);
  text("金幣：" + coinCount, 24, 62);

  textAlign(RIGHT, CENTER);

  int progress = 0;

  if (songSeconds > 0) {
    progress = int(
      playedSeconds / songSeconds * 100
    );
  }

  progress = constrain(progress, 0, 100);

  text(
    "進度：" + progress + "%",
    width - 24, 30
  );

  // 音樂時間
  if (songSeconds > 0) {

    textSize(16);

    text(
      "音樂：" +
      nf(playedSeconds, 0, 1) +
      " / " +
      nf(songSeconds, 0, 1) +
      " 秒",
      width - 24, 62
    );
  }

  // Maker UNO 蜂鳴器音量等級
  textAlign(LEFT, CENTER);
  textSize(15);
  text("蜂鳴器音量：" + buzzerVolume + "/10", 24, 94);
  textAlign(RIGHT, CENTER);

  // 時間進度條
  noStroke();

  fill(255, 70);
  rect(300, 25, 350, 12, 6);

  fill(#7CD6C8);
  rect(
    300, 25,
    350 * progress / 100.0,
    12, 6
  );

  textAlign(CENTER, CENTER);
}


// ======================================
// 18. 提示畫面
// ======================================

void drawMessage(
  String title,
  String line1,
  String line2
) {

  noStroke();

  fill(0, 45);
  rect(178, 128, 620, 250, 24);

  fill(248, 250, 252);
  rect(170, 120, 620, 250, 24);

  fill(#5CA7C8);
  textSize(42);
  text(title, width/2, 190);

  fill(#40657C);
  textSize(24);
  text(line1, width/2, 265);

  fill(#5F7586);
  textSize(19);
  text(line2, width/2, 320);
}


// ======================================
// 19. 結束遊戲
// ======================================

void endGame(boolean success) {

  state = success ? 3 : 2;

  // 遊戲結束時通知 Maker UNO 停止演奏
  if (makerPort != null) {
    makerPort.write('X');
  }
}


// ======================================
// 20. 鍵盤控制
// ======================================

void keyPressed() {

  // P：遊戲中暫停，暫停時繼續
  if (key == 'p' || key == 'P') {

    if (state == 1) {
      playedSeconds = constrain(
        (millis() - gameStartMs) / 1000.0,
        0,
        songSeconds
      );
      state = 4;
      if (makerPort != null) makerPort.write('P');
    }
    else if (state == 4) {
      gameStartMs = millis() - int(playedSeconds * 1000);
      lastTickMs = millis();
      state = 1;
      if (makerPort != null) makerPort.write('P');
    }
    return;
  }
  
  // A / S / D / F：收集金幣
  if (state == 1) {
  
    char pressedKey = Character.toUpperCase(key);
  
    if (pressedKey == 'A' ||
        pressedKey == 'S' ||
        pressedKey == 'D' ||
        pressedKey == 'F') {
  
      tryCollectCoin(pressedKey);
      return;
    }
  }

  // Enter：開始或重新挑戰
  if (key == ENTER || key == RETURN ||
      keyCode == 10 || keyCode == 13) {

    if (state == 0 || state == 2 || state == 3) {
      startGame();
    }
    return;
  }

  // 空白鍵或方向鍵上：跳躍
  boolean jumpKey =
    key == ' ' ||
    (key == CODED && keyCode == UP);

  if (state == 1 && jumpKey && !jumpHeld) {

    jumpHeld = true;

    if (onGround) {
      vy = jumpPower;
      onGround = false;
    }
  }
}

void keyReleased() {

  if (key == ' ' ||
      (key == CODED && keyCode == UP)) {

    jumpHeld = false;
  }
}


// ======================================
// 21. 建立地圖物件
// ======================================

void addSolid(
  float x, float y,
  float w, float h
) {
  solids.add(new Solid(x, y, w, h));
}


void addCoin(float x, float y) {

  // 隨機選擇 A、S、D、F
  char[] keys = {'A', 'S', 'D', 'F'};

  char selectedKey = keys[int(random(4))];

  coins.add(new Coin(x, y, selectedKey));
}


void addCoinRow(
  float startX,
  float y,
  int count,
  float spacing
) {

  for (int i = 0; i < count; i++) {
    addCoin(
      startX + i * spacing,
      y
    );
  }
}


void addSpike(
  float x, float y,
  float w, float h
) {
  spikes.add(new Spike(x, y, w, h));
}


// ======================================
// 22. 關閉程式
// ======================================

void dispose() {

  if (makerPort != null) {
    makerPort.write('X');
    makerPort.stop();
  }
}


// ======================================
// 23. 地圖物件類別
// ======================================

class Solid {

  float x, y, w, h;

  Solid(
    float x, float y,
    float w, float h
  ) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
  }
}


class Coin {

  float x, y;
  boolean collected = false;

  // 金幣指定按鍵
  char requiredKey;

  Coin(float x, float y, char requiredKey) {
    this.x = x;
    this.y = y;
    this.requiredKey = requiredKey;
  }
}


class Spike {

  float x, y, w, h;

  Spike(
    float x, float y,
    float w, float h
  ) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
  }
}
