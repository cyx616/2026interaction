
// RhythmMaster 2.0
// 第一階段：像素角色與基本跑酷系統

// 遊戲狀態
int gameState = 0;
// 0 = 開始畫面
// 1 = 遊戲進行中
// 2 = 暫停

// 角色設定
float playerX = 180;
float playerY;
float playerWidth = 40;
float playerHeight = 56;

float velocityY = 0;
float gravity = 0.8;
float jumpPower = -14;

boolean onGround = true;

// 地面設定
float groundY = 400;
float groundOffset = 0;
float scrollSpeed = 4;

// 地形設定
float[] terrainHeight = {
  400, 400, 380, 360, 360, 380, 400, 400
};

int terrainBlockWidth = 150;

// 障礙物設定
int obstacleCount = 3;

float[] obstacleX = new float[obstacleCount];

float obstacleY;
float obstacleWidth = 35;
float obstacleHeight = 45;

float obstacleSpeed = 5;
// 遊戲結束判斷
boolean gameOver = false;

// 金幣設定
float coinX = 1250;
float coinY;
float coinSize = 24;

boolean coinVisible = true;

// 分數設定
int score = 0;

void setup() {
  size(900, 500);
  frameRate(60);

  playerY = groundY - playerHeight;
  obstacleY = groundY - obstacleHeight;

  // 設定三個障礙物的初始位置
  for (int i = 0; i < obstacleCount; i++) {
    obstacleX[i] = width + 100 + i * 350;
  }
  coinY = groundY - 100;
}




void draw() {
  background(135, 206, 235);

  // 繪製背景
  drawBackground();

  // 繪製地面
  drawGround();

  // 開始畫面
  if (gameState == 0) {
    drawStartScreen();
  }

  // 遊戲進行中
  else if (gameState == 1) {

    updatePlayer();

    updateObstacle();
    updateCoin();

    checkCollision();
    checkCoin();

    drawObstacle();
    drawCoin();
    drawPlayer();
    drawScore();

    groundOffset += scrollSpeed;

    // 碰撞後結束遊戲
    if (gameOver) {
      gameState = 3;
    }
  }

  // 暫停畫面
  else if (gameState == 2) {
    drawObstacle();
    drawCoin();
    drawPlayer();
    drawScore();
    drawPauseScreen();
  }

  // 遊戲結束畫面
  else if (gameState == 3) {
    drawObstacle();
    drawCoin();
    drawPlayer();
    drawScore();
    drawGameOver();
  }
}





// 繪製背景
void drawBackground() {
  noStroke();

  fill(255);
  ellipse(150, 100, 70, 35);
  ellipse(185, 100, 60, 40);

  ellipse(500, 150, 80, 35);
  ellipse(540, 150, 60, 40);

  fill(100, 180, 100);
  rect(0, groundY, width, height - groundY);
}

// 繪製地面與移動效果
void drawGround() {

  // 繪製高低起伏的地形
  noStroke();
  fill(90, 160, 80);

  beginShape();

  for (int x = 0; x <= width; x += 10) {

    // 計算目前地形所在區段
    float worldX = x + groundOffset;

    int index = int(worldX / terrainBlockWidth);
    int nextIndex = (index + 1) % terrainHeight.length;

    // 計算區段內的位置
    float percent = (worldX % terrainBlockWidth) / terrainBlockWidth;

    // 計算目前地形高度
    int currentIndex = index % terrainHeight.length;

    float y = lerp(
      terrainHeight[currentIndex],
      terrainHeight[nextIndex],
      percent
    );

    vertex(x, y);
  }

  // 將地形下方封閉
  vertex(width, groundY);
  vertex(0, groundY);

  endShape(CLOSE);

  // 保留原本的地面線條
  stroke(60, 120, 60);
  strokeWeight(3);
  line(0, groundY, width, groundY);

  // 保留原本的地面移動裝飾
  stroke(220, 200, 120);
  strokeWeight(2);

  for (int i = 0; i < 30; i++) {
    float x = i * 40 - (groundOffset % 40);
    line(x, groundY + 20, x + 15, groundY + 20);
  }
}

// 繪製所有障礙物
void drawObstacle() {

  noStroke();

  for (int i = 0; i < obstacleCount; i++) {

    // 障礙物主體
    fill(100, 80, 60);
    rect(obstacleX[i], obstacleY,
         obstacleWidth, obstacleHeight);

    // 障礙物裝飾
    fill(70, 50, 40);
    rect(obstacleX[i] + 5, obstacleY + 10, 8, 8);
    rect(obstacleX[i] + 22, obstacleY + 25, 8, 8);
  }
}


// 更新所有障礙物位置
void updateObstacle() {
  
  // 根據分數調整障礙物速度
  obstacleSpeed = 5 + score / 50.0;

  // 限制最高速度為 10
  if (obstacleSpeed > 10) {
    obstacleSpeed = 10;
  }

  for (int i = 0; i < obstacleCount; i++) {

    // 障礙物向左移動
    obstacleX[i] -= obstacleSpeed;

    // 離開畫面後重新出現
    if (obstacleX[i] + obstacleWidth < 0) {

      float lastX = obstacleX[0];

      // 找出目前最右側的障礙物
      for (int j = 1; j < obstacleCount; j++) {
        if (obstacleX[j] > lastX) {
          lastX = obstacleX[j];
        }
      }

      // 設定新的隨機間距
      obstacleX[i] = lastX + random(250, 450);
    }
  }
}


// 判斷角色是否碰到障礙物
void checkCollision() {

  for (int i = 0; i < obstacleCount; i++) {

    if (playerX + playerWidth > obstacleX[i] &&
        playerX < obstacleX[i] + obstacleWidth &&
        playerY + playerHeight > obstacleY &&
        playerY < obstacleY + obstacleHeight) {

      gameOver = true;
    }
  }
}

// 更新角色位置
void updatePlayer() {

  // 重力效果
  velocityY += gravity;
  playerY += velocityY;

  // 落地判定
  if (playerY >= groundY - playerHeight) {
    playerY = groundY - playerHeight;
    velocityY = 0;
    onGround = true;
  }

  // 角色保持在畫面內
  if (playerY < 0) {
    playerY = 0;
    velocityY = 0;
  }
}

// 繪製像素角色與跑步動畫
void drawPlayer() {

  noStroke();

  // 判斷目前是否在跑步
  // 每 8 個畫面切換一次動畫
  int runFrame = (frameCount / 8) % 2;

  // 頭部
  fill(255, 200, 150);
  rect(playerX + 8, playerY, 24, 16);

  // 頭髮
  fill(60, 40, 30);
  rect(playerX + 8, playerY, 24, 6);
  rect(playerX + 4, playerY + 6, 8, 8);

  // 身體
  fill(50, 100, 220);
  rect(playerX + 4, playerY + 16, 32, 24);

  // 手臂
  fill(255, 200, 150);

  if (onGround && gameState == 1) {
    // 跑步時手臂交替擺動
    if (runFrame == 0) {
      rect(playerX, playerY + 18, 8, 18);
      rect(playerX + 32, playerY + 22, 8, 18);
    } else {
      rect(playerX, playerY + 22, 8, 18);
      rect(playerX + 32, playerY + 18, 8, 18);
    }
  } else {
    // 跳躍或非遊戲狀態時保持固定
    rect(playerX, playerY + 18, 8, 18);
    rect(playerX + 32, playerY + 18, 8, 18);
  }

  // 腿部
  fill(40, 40, 40);

  if (onGround && gameState == 1) {
    // 跑步動畫：左右腳交替
    if (runFrame == 0) {
      rect(playerX + 4, playerY + 40, 12, 16);
      rect(playerX + 24, playerY + 40, 12, 10);
    } else {
      rect(playerX + 4, playerY + 40, 12, 10);
      rect(playerX + 24, playerY + 40, 12, 16);
    }
  } else {
    // 跳躍時保持固定姿勢
    rect(playerX + 6, playerY + 40, 12, 16);
    rect(playerX + 22, playerY + 40, 12, 16);
  }
}

// 繪製金幣
void drawCoin() {

  if (coinVisible) {

    noStroke();

    // 金幣外框
    fill(220, 160, 0);
    rect(coinX, coinY, coinSize, coinSize);

    // 金幣內部
    fill(255, 220, 0);
    rect(coinX + 5, coinY + 4, 14, 16);

    // 金幣亮點
    fill(255, 255, 180);
    rect(coinX + 8, coinY + 6, 5, 5);
  }
}

// 更新金幣位置
void updateCoin() {

  // 金幣向左移動
  if (coinVisible) {

    coinX -= obstacleSpeed;

    // 金幣離開畫面後重新出現
    if (coinX + coinSize < 0) {
      coinX = width + random(200, 500);
    }
  }
}

// 判斷玩家是否收集金幣
void checkCoin() {

  if (coinVisible &&
      playerX + playerWidth > coinX &&
      playerX < coinX + coinSize &&
      playerY + playerHeight > coinY &&
      playerY < coinY + coinSize) {

    // 收集成功
    score += 10;

    // 隱藏已收集的金幣
    coinVisible = false;

    // 設定下一枚金幣的位置
    coinX = width + random(250, 500);

    // 顯示下一枚金幣
    coinVisible = true;
  }
}

// 顯示目前分數
void drawScore() {

  fill(0);
  textAlign(LEFT);
  textSize(25);

  text("SCORE: " + score, 25, 40);
}

// 開始畫面
void drawStartScreen() {
  fill(0);
  textAlign(CENTER);
  textSize(36);
  text("RhythmMaster 2.0", width / 2, 220);

  textSize(22);
  text("Press ENTER to Start", width / 2, 270);

  drawPlayer();
}

// 暫停畫面
void drawPauseScreen() {
  fill(0, 150);
  rect(0, 0, width, height);

  fill(255);
  textAlign(CENTER);
  textSize(40);
  text("PAUSED", width / 2, 230);

  textSize(20);
  text("Press P to Continue", width / 2, 275);
}

// 遊戲結束畫面
void drawGameOver() {

  fill(0, 150);
  rect(0, 0, width, height);

  fill(255, 50, 50);
  textAlign(CENTER);

  textSize(45);
  text("GAME OVER", width / 2, 200);

  fill(255);
  textSize(25);
  text("FINAL SCORE: " + score, width / 2, 250);

  textSize(20);
  text("Press ENTER to Restart", width / 2, 300);
}

// 鍵盤操作
void keyPressed() {

  // 開始遊戲或重新開始
  if (keyCode == ENTER || keyCode == RETURN) {

    if (gameState == 0 || gameState == 3) {

      gameState = 1;

      // 重置角色
      playerY = groundY - playerHeight;
      velocityY = 0;
      onGround = true;

      // 重置所有障礙物
      for (int i = 0; i < obstacleCount; i++) {
        obstacleX[i] = width + 100 + i * 350;
      }
      
      // 重置金幣
      coinX = width + 350;
      coinVisible = true;
      
      // 重置分數
      score = 0;
      
      // 重置遊戲狀態
      gameOver = false;
      groundOffset = 0;
    }
  }

  // 跳躍
  if (key == ' ' && gameState == 1 && onGround) {
    velocityY = jumpPower;
    onGround = false;
  }

  // 暫停與繼續
  if (key == 'p' || key == 'P') {

    if (gameState == 1) {
      gameState = 2;
    }
    else if (gameState == 2) {
      gameState = 1;
    }
  }
}
