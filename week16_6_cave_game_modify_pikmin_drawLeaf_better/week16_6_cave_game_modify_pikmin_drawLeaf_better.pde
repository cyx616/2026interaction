// week16_6_cave_game_modify_pikmin_drawLeaf_better
// 修改自 week16_5_cave_game_solve_drawRocks_y_problem
// 看結果，腳很不自然，需要修改
// Q: 其實根本就不需要腳，就有在動的效果，但是葉子會晃動。
// 可是目前畫出來非常的不真實，可以修改嗎？
// AI: 我看了您提供的影片，確實可以把腳的動畫拿掉。
// 原本的遊戲透過背景與前景的不斷移動，就已經有很自然的前進效果。
// 仔細觀察影片中的皮克敏，我發現有幾個地方值得修改：
// - 葉片：不是水平的橢圓形，而是細長、有弧度、兩端尖尖的葉子，向後飄動。
// - 頭上的莖：比較細長，而且向後彎曲，會連同葉子一起晃動。
// - 身體：頭比較大、身體比較小，並帶有一些圓潤的立體感。
// - 眼睛：朝向右側，帶有白色眼球和黑色瞳孔。
// - 動畫：不必畫腳，身體稍微上下浮動，再搭配葉片晃動，就可以營造移動感。
// - 角色差異：紅色皮克敏有尖鼻子，黃色有大耳朵，紫色的身體比較胖。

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
// 皮克敏角色群
// =====================================
void drawPikmin() {

  // 紫色
  drawOnePikmin(160, 300, 1.1, #D502E5, 3);

  // 藍色
  drawOnePikmin(205, 300, 1.0, #0017FF, 2);

  // 黃色
  drawOnePikmin(250, 300, 1.0, #FFDD2E, 1);

  // 紅色
  drawOnePikmin(295, 300, 1.0, #FF0818, 0);
}


// =====================================
// 單隻皮克敏
// type：0紅、1黃、2藍、3紫
// =====================================
void drawOnePikmin(float x, float y,
                   float s, color c, int type) {

  pushMatrix();
  translate(x, y);

  // 不同角色有不同的浮動相位
  float t = frameCount * 0.045 + type * 0.8;

  // 身體輕微上下浮動
  float bounce = sin(t) * 1.8;

  translate(0, bounce);
  scale(s);

  noStroke();

  // 紫色皮克敏身體比較胖
  float bodyW = (type == 3) ? 27 : 19;
  float bodyH = (type == 3) ? 29 : 25;

  // =================================
  // 1. 黃色皮克敏的大耳朵
  // =================================

  if (type == 1) {
    fill(c);

    ellipse(-10, -32, 12, 25);
    ellipse(10, -32, 12, 25);

    fill(#FFE991);
    ellipse(-10, -32, 5, 17);
    ellipse(10, -32, 5, 17);
  }

  // =================================
  // 2. 身體
  // =================================

  fill(c);

  ellipse(0, -17, bodyW, bodyH);

  // 身體亮面，增加立體感
  fill(255, 35);
  ellipse(-5, -25, bodyW * 0.38, bodyH * 0.45);

  // =================================
  // 3. 頭部
  // =================================

  fill(c);
  ellipse(2, -34, 22, 21);

  // =================================
  // 4. 紅色皮克敏的尖鼻子
  // =================================

  if (type == 0) {
    fill(c);

    beginShape();
    vertex(9, -34);
    vertex(22, -32);
    vertex(10, -29);
    endShape(CLOSE);
  }

  // 藍色皮克敏的嘴部
  if (type == 2) {
    fill(#0649A0);
    ellipse(9, -25, 8, 6);
  }

  // =================================
  // 5. 側面眼睛
  // =================================

  fill(255);
  ellipse(8, -37, 8, 10);

  fill(15);
  ellipse(10, -37, 3.5, 6);

  fill(255);
  ellipse(10, -39, 1.5, 2);

  // =================================
  // 6. 頭上的莖與葉子
  // =================================

  // 葉片擺動
  float leafAngle = sin(t * 1.3) * 0.12;

  pushMatrix();

  translate(0, -43);
  rotate(leafAngle);

  // 彎曲的細莖
  stroke(#559D3C);
  strokeWeight(2);

  noFill();

  bezier(
    0, 0,
    -4, -9,
    -12, -13,
    -16, -19
  );

  // 葉子
  pushMatrix();

  translate(-16, -19);

  rotate(-0.25);

  noStroke();
  fill(#48B94D);

  beginShape();

  vertex(0, 0);

  bezierVertex(
    -9, -7,
    -23, -9,
    -33, -3
  );

  bezierVertex(
    -24, 2,
    -10, 4,
    0, 0
  );

  endShape(CLOSE);

  // 葉脈
  stroke(#318A3A);
  strokeWeight(1);

  line(0, 0, -28, -3);

  popMatrix();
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
