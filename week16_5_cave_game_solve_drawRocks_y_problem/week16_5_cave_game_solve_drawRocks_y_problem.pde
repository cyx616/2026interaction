// week16_5_cave_game_solve_drawRocks_y_problem
// Q: 在 drawRocks() 的 baseY 高度可能有問題，導致地上的石頭跟地面有時會出現一點縫隙，要怎麼改才能解決？
// A: 感謝提醒與確認！我先解釋這份之前的 drawRocks() 程式，
// 其實左右石頭跟起伏地面沒有完全重疊所造成的細縫，上方的鐘乳石其實也有相同的情況，
// 中間...
// vertex(x+w, height); // 新增：往下延伸
// vertex(x+w, height); // 新增：往下延伸
// 修改自 week16_4_cave_game_pen11_after_example_pikmin
// 給一個美術設計的範例圖，請它嘗試學習、模仿前端美術設計
// ChatGPT：長方形改成「不規則的岩壁剪影」，再加入藍色漸層、發光水晶、植物及遠處石
// 主題：皮克敏藍色水晶洞窟
// 功能：藍色漸層、多層岩壁、鐘乳石、水晶、植物、皮克敏走路動畫

void setup() {
  size(600, 400);
  noStroke();
}

void draw() {
  drawBackground();    // 背景與遠方岩壁
  drawCeiling();       // 上方洞窟岩壁
  drawPikmin();        // 皮克敏角色
  drawForeground();    // 前景岩石
  drawCrystals();      // 發光水晶
  drawPlants();        // 洞窟植物
}


// =====================================
// 1. 背景：藍色漸層
// =====================================
void drawBackground() {

  for (int y = 0; y < height; y++) {
    color c = lerpColor(#07345E, #168ED5, y / float(height));
    stroke(c);
    line(0, y, width, y);
  }

  noStroke();

  // 遠方岩壁：移動較慢
  float shift = frameCount * 0.2 % 300;

  fill(#064477);

  for (int i = 0; i < 4; i++) {
    float x = i * 200 - shift;

    beginShape();
    vertex(x, 190);
    bezierVertex(x + 30, 140, x + 50, 115, x + 85, 145);
    bezierVertex(x + 120, 165, x + 140, 115, x + 175, 145);
    bezierVertex(x + 195, 165, x + 190, 185, x + 200, 190);

    vertex(x + 200, height);
    vertex(x, height);
    endShape(CLOSE);
  }

  // 遠方岩壁亮面
  fill(#0A6195);

  for (int i = 0; i < 4; i++) {
    float x = i * 200 - shift;

    beginShape();
    vertex(x + 40, 170);
    bezierVertex(x + 65, 140, x + 85, 145, x + 105, 165);
    bezierVertex(x + 125, 180, x + 145, 155, x + 160, 165);
    vertex(x + 160, 185);
    vertex(x + 40, 185);
    endShape(CLOSE);
  }
}


// =====================================
// 2. 上方洞窟岩壁與鐘乳石
// =====================================
void drawCeiling() {

  float shift = frameCount * 0.35 % 600;

  // 洞窟天花板主體
  fill(#052D55);
  noStroke();

  beginShape();

  vertex(0, 0);
  vertex(width, 0);

  bezierVertex(570, 35, 550, 70, 525, 65);
  bezierVertex(495, 60, 490, 105, 460, 95);
  bezierVertex(430, 85, 425, 45, 390, 55);
  bezierVertex(360, 65, 350, 105, 320, 90);
  bezierVertex(290, 75, 290, 45, 260, 50);
  bezierVertex(225, 55, 215, 110, 190, 95);
  bezierVertex(160, 80, 165, 45, 130, 55);
  bezierVertex(95, 65, 90, 95, 65, 85);
  bezierVertex(35, 75, 30, 45, 0, 65);

  // 延伸至畫面頂端，避免上方出現縫隙
  vertex(0, 0);

  endShape(CLOSE);

  // 鐘乳石：大小不一、形狀不規則
  for (int i = 0; i < 7; i++) {
    float x = i * 105 - shift;

    float w = 25 + (i % 3) * 12;
    float h = 35 + (i % 4) * 15;

    drawStalactite(x, 65, w, h);
  }
}


// =====================================
// 3. 自然鐘乳石
// =====================================
void drawStalactite(float x, float y, float w, float h) {

  noStroke();

  fill(#07517B);

  beginShape();

  vertex(x - w / 2, y);

  bezierVertex(
    x - w / 2 - 5, y + h * 0.3,
    x - w * 0.25, y + h * 0.7,
    x, y + h
  );

  bezierVertex(
    x + w * 0.3, y + h * 0.7,
    x + w / 2 + 5, y + h * 0.3,
    x + w / 2, y
  );

  vertex(x - w / 2, y);

  endShape(CLOSE);

  // 岩石亮面
  fill(#116A99);

  beginShape();

  vertex(x - w * 0.2, y + 5);
  bezierVertex(
    x - w * 0.1, y + h * 0.3,
    x - w * 0.05, y + h * 0.55,
    x, y + h * 0.65
  );

  bezierVertex(
    x + w * 0.1, y + h * 0.4,
    x + w * 0.15, y + h * 0.2,
    x + w * 0.2, y + 5
  );

  endShape(CLOSE);
}


// =====================================
// 4. 皮克敏角色群
// =====================================
void drawPikmin() {

  drawOnePikmin(160, 300, 1.1, #D502E5);
  drawOnePikmin(205, 300, 1.0, #0017FF);
  drawOnePikmin(250, 300, 1.0, #FFDD2E);
  drawOnePikmin(295, 300, 1.0, #FF0818);
}


// =====================================
// 5. 單隻皮克敏：側面走路動畫
// =====================================
void drawOnePikmin(float x, float y, float s, color c) {

  pushMatrix();
  translate(x, y);
  scale(s);

  float step = sin(frameCount * 0.15 + x * 0.05);
  float bounce = abs(step) * 2;

  translate(0, -bounce);
  rotate(step * 0.035);

  // 身體
  noStroke();
  fill(c);

  beginShape();
  vertex(-9, -34);
  bezierVertex(-16, -34, -17, -24, -16, -13);
  bezierVertex(-15, -3, -11, 5, -7, 10);
  bezierVertex(-4, 14, -2, 17, 0, 17);
  bezierVertex(3, 17, 5, 12, 8, 6);
  bezierVertex(13, -3, 17, -17, 14, -27);
  bezierVertex(12, -36, 0, -40, -9, -34);
  endShape(CLOSE);

  // 左右腳
  fill(c);

  pushMatrix();
  translate(-5, 10);
  rotate(step * 0.08);
  ellipse(0, 4, 5, 10);
  popMatrix();

  pushMatrix();
  translate(5, 10);
  rotate(-step * 0.08);
  ellipse(0, 4, 5, 10);
  popMatrix();

  // 側面眼睛
  fill(255);
  ellipse(10, -24, 10, 13);

  fill(20);
  ellipse(13, -24, 4, 7);

  fill(255);
  ellipse(13, -26, 2, 2);

  // 頭頂莖
  stroke(c);
  strokeWeight(4);
  noFill();

  bezier(-2, -35, -3, -47, -15, -51, -18, -57);

  // 葉子
  pushMatrix();
  translate(-18, -57);
  rotate(step * 0.12);

  noStroke();
  fill(#8ACB42);

  beginShape();
  vertex(0, 0);
  bezierVertex(-12, -8, -27, -8, -34, -3);
  bezierVertex(-24, 5, -10, 5, 0, 0);
  endShape(CLOSE);

  stroke(#5B9F35);
  strokeWeight(1);
  line(0, 0, -27, -3);

  popMatrix();

  popMatrix();
}


// =====================================
// 6. 前景不規則岩石
// =====================================
void drawForeground() {

  float shift = frameCount * 0.8 % 600;

  fill(#07345D);
  noStroke();

  drawFloor(-shift);
  drawFloor(600 - shift);

  // 前景亮面
  drawFloorHighlight(-shift);
  drawFloorHighlight(600 - shift);
}


// =====================================
// 7. 地面岩石：延伸至 height
// =====================================
void drawFloor(float ox) {

  pushMatrix();
  translate(ox, 0);

  fill(#07345D);
  noStroke();

  beginShape();

  vertex(0, 340);

  bezierVertex(30, 330, 40, 350, 65, 345);
  bezierVertex(95, 335, 95, 305, 125, 300);
  bezierVertex(150, 295, 155, 350, 185, 355);

  bezierVertex(215, 355, 225, 320, 245, 300);
  bezierVertex(265, 270, 280, 275, 295, 310);
  bezierVertex(310, 340, 330, 365, 355, 355);

  bezierVertex(385, 340, 385, 300, 415, 310);
  bezierVertex(445, 320, 450, 365, 475, 355);

  bezierVertex(510, 345, 520, 300, 550, 285);
  bezierVertex(580, 270, 590, 330, 615, 345);

  vertex(615, height);
  vertex(0, height);

  endShape(CLOSE);

  popMatrix();
}


// =====================================
// 8. 地面岩石亮面
// =====================================
void drawFloorHighlight(float ox) {

  pushMatrix();
  translate(ox, 0);

  noFill();
  stroke(#1090B5, 150);
  strokeWeight(3);

  bezier(0, 340, 35, 320, 50, 355, 85, 340);
  bezier(185, 355, 215, 355, 225, 310, 245, 300);
  bezier(355, 355, 390, 335, 395, 290, 415, 310);
  bezier(475, 355, 510, 345, 520, 300, 550, 285);

  noStroke();

  popMatrix();
}


// =====================================
// 9. 發光水晶
// =====================================
void drawCrystals() {

  float shift = frameCount * 0.6 % 600;

  for (int i = 0; i < 7; i++) {
    float x = i * 100 - shift;
    float y = 340 + sin(i * 2.0) * 5;

    drawCrystal(x, y, 22 + (i % 3) * 5);
  }
}


// =====================================
// 10. 水晶外觀與光暈
// =====================================
void drawCrystal(float x, float y, float s) {

  noStroke();

  // 外圍光暈
  fill(40, 220, 255, 25);
  ellipse(x, y - s / 2, s * 2.5, s * 2.5);

  fill(40, 220, 255, 45);
  ellipse(x, y - s / 2, s * 1.6, s * 1.6);

  // 水晶本體
  fill(#24BFFF);

  beginShape();
  vertex(x, y);
  vertex(x + s * 0.2, y - s);
  vertex(x + s * 0.5, y - s * 1.5);
  vertex(x + s * 0.8, y - s * 0.5);
  vertex(x + s, y);
  endShape(CLOSE);

  // 水晶亮面
  fill(#A7F9FF);

  beginShape();
  vertex(x + s * 0.2, y - s * 0.1);
  vertex(x + s * 0.5, y - s * 1.5);
  vertex(x + s * 0.55, y - s * 0.2);
  endShape(CLOSE);
}


// =====================================
// 11. 洞窟植物
// =====================================
void drawPlants() {

  float shift = frameCount * 0.7 % 600;

  for (int i = 0; i < 6; i++) {
    float x = i * 115 - shift;

    drawPlant(x, 365);
  }
}


// =====================================
// 12. 植物造型
// =====================================
void drawPlant(float x, float y) {

  // 植物莖
  stroke(#28BFAE);
  strokeWeight(2);
  noFill();

  bezier(x, y,
         x - 8, y - 20,
         x + 10, y - 30,
         x + 5, y - 45);

  noStroke();

  // 葉片
  fill(#18C9A0);
  ellipse(x - 7, y - 20, 15, 7);

  fill(#38E6B4);
  ellipse(x + 5, y - 32, 15, 7);

  // 發光花朵
  fill(40, 255, 200, 35);
  ellipse(x + 5, y - 45, 25, 25);

  fill(#80FFE4);
  ellipse(x + 5, y - 45, 7, 7);
}
