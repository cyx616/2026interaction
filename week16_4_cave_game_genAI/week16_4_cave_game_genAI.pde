//week16_4_cave_game_pen11_after_example_pikmin
//給一個美術設計的範例圖,請他嘗試學習、模仿前端美術設計
//ChatGPT:長方形改成[不規則的岩壁剪影],再加入藍色漸層,發光水晶、植物及鐘乳石

//下面是生成的程式碼


// week16_3_cave_game_pikmin
// 藍色水晶洞窟：多層岩壁、鐘乳石、水晶與植物
void setup() {
  size(600, 400);
  noStroke();
}

void draw() {
  drawGradient();       // 藍色漸層背景
  drawFarCave();        // 遠方岩壁
  drawStalactites();    // 上方鐘乳石
  drawMidCrystals();    // 中景發光水晶
  drawPikmin();         // 皮克敏角色
  drawForeground();     // 前景岩壁
  drawPlants();         // 洞窟植物
}

// =====================================
// 1. 藍色漸層背景
// =====================================
void drawGradient() {
  color topColor = color(#063B91);
  color bottomColor = color(#13A9F5);

  for (int y = 0; y < height; y++) {
    float amount = map(y, 0, height, 0, 1);
    stroke(lerpColor(topColor, bottomColor, amount));
    line(0, y, width, y);
  }
  noStroke();
}

// =====================================
// 2. 遠方岩壁：移動最慢
// =====================================
void drawFarCave() {
  float shift = frameCount % 300 / 4.0;

  fill(#07528D);

  for (int i = 0; i < 5; i++) {
    float x = i * 150 - shift;

    beginShape();
    vertex(x, 170);
    vertex(x + 30, 130);
    vertex(x + 65, 155);
    vertex(x + 100, 100);
    vertex(x + 135, 165);
    vertex(x + 150, 190);
    vertex(x + 150, 350);
    vertex(x, 350);
    endShape(CLOSE);
  }

  // 遠方岩壁的亮藍色輪廓
  fill(#0875B2);

  for (int i = 0; i < 5; i++) {
    float x = i * 150 - shift;

    triangle(x + 65, 155,
             x + 100, 100,
             x + 115, 165);
  }
}


 // =====================================
 // 上方洞窟岩壁與自然鐘乳石
 // =====================================
void drawStalactites() {

  float shift = frameCount % 220 / 2.5;

  // 第一層：整片洞窟天花板
  noStroke();
  fill(#06345F);

  beginShape();
  vertex(0, 0);
  vertex(600, 0);
  vertex(600, 65);

  // 右側不規則岩壁
  bezierVertex(570, 72, 570, 45, 545, 58);
  bezierVertex(515, 75, 510, 105, 485, 68);
  bezierVertex(465, 42, 450, 55, 430, 72);
  bezierVertex(400, 95, 390, 65, 370, 52);
  bezierVertex(340, 35, 330, 75, 305, 65);
  bezierVertex(280, 55, 270, 25, 245, 55);
  bezierVertex(220, 85, 210, 100, 190, 60);
  bezierVertex(165, 30, 145, 45, 125, 65);
  bezierVertex(95, 90, 85, 50, 60, 60);
  bezierVertex(35, 70, 25, 80, 0, 65);

  endShape(CLOSE);


  // 第二層：移動中的鐘乳石
  for (int i = 0; i < 8; i++) {

    float x = i * 100 - shift;

    // 每根鐘乳石大小不同
    float w = 35 + (i % 3) * 12;
    float h = 45 + (i % 4) * 22;

    drawOrganicRock(x, 38, w, h);
  }
}


// =====================================
// 自然彎曲鐘乳石
// =====================================
void drawOrganicRock(float x, float y, float w, float h) {

  noStroke();

  // 岩石主體
  fill(#0A4978);

  beginShape();

  vertex(x - w / 2, y);

  bezierVertex(
    x - w / 2 - 5, y + h * 0.35,
    x - w * 0.25, y + h * 0.65,
    x - w * 0.12, y + h * 0.82
  );

  bezierVertex(
    x, y + h * 1.05,
    x + w * 0.12, y + h * 0.9,
    x + w * 0.2, y + h * 0.65
  );

  bezierVertex(
    x + w * 0.4, y + h * 0.35,
    x + w / 2, y + 10,
    x + w / 2, y
  );

  endShape(CLOSE);


  // 岩石內側的藍色亮面
  fill(#116394);

  beginShape();

  vertex(x - w * 0.25, y + 5);

  bezierVertex(
    x - w * 0.15, y + h * 0.3,
    x - w * 0.1, y + h * 0.55,
    x, y + h * 0.7
  );

  bezierVertex(
    x + w * 0.1, y + h * 0.5,
    x + w * 0.12, y + h * 0.25,
    x + w * 0.25, y + 5
  );

  endShape(CLOSE);
}


// =====================================
// 4. 中景發光水晶
// =====================================
void drawMidCrystals() {
  float shift = frameCount % 220 / 3.0;

  for (int i = 0; i < 7; i++) {
    float x = i * 100 - shift;
    float y = 305 + sin(i * 2.0) * 8;

    drawCrystal(x, y, 25);
  }
}

// =====================================
// 5. 水晶繪製函式
// =====================================
void drawCrystal(float x, float y, float s) {

  // 水晶外圍光暈
  noStroke();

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
 // 皮克敏角色群
 // =====================================
void drawPikmin() {

  // 紫色皮克敏
  drawOnePikmin(160, 300, 1.1, #D502E5);

  // 藍色皮克敏
  drawOnePikmin(205, 300, 1.0, #0017FF);

  // 黃色皮克敏
  drawOnePikmin(250, 300, 1.0, #FFDD2E);

  // 紅色皮克敏
  drawOnePikmin(295, 300, 1.0, #FF0818);
}


// =====================================
// 單隻皮克敏
// 側面造型：面向右方
// =====================================
void drawOnePikmin(float x, float y, float s, color c) {

  pushMatrix();
  translate(x, y);
  scale(s);

  // 行走動畫
  float step = sin(frameCount * 0.22 + x * 0.05);
  float bounce = abs(step) * 2;

  // 身體上下移動及左右傾斜
  translate(0, -bounce);
  rotate(step * 0.035);

  noStroke();

  // =================================
  // 1. 身體：水滴形
  // =================================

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


  // =================================
  // 2. 腳部：左右交替
  // =================================

  fill(c);

  float leg1 = step * 3;
  float leg2 = -step * 3;

  // 左腳
  pushMatrix();
  translate(-5, 10);
  rotate(leg1 * 0.06);
  ellipse(0, 4, 5, 10);
  popMatrix();

  // 右腳
  pushMatrix();
  translate(5, 10);
  rotate(leg2 * 0.06);
  ellipse(0, 4, 5, 10);
  popMatrix();


  // =================================
  // 3. 眼睛：側面單眼
  // =================================

  fill(255);
  ellipse(10, -24, 10, 13);

  fill(20);
  ellipse(13, -24, 4, 7);

  // 眼睛亮點
  fill(255);
  ellipse(13, -26, 2, 2);


  // =================================
  // 4. 頭頂彎曲的莖
  // =================================

  stroke(c);
  strokeWeight(4);
  noFill();

  bezier(
    -2, -35,
    -3, -47,
    -15, -51,
    -18, -57
  );


  // =================================
  // 5. 頭頂葉子
  // =================================

  pushMatrix();

  translate(-18, -57);

  // 葉子跟著走路搖擺
  rotate(step * 0.12);

  noStroke();

  fill(#8ACB42);

  beginShape();
  vertex(0, 0);

  bezierVertex(-12, -8, -27, -8, -34, -3);
  bezierVertex(-24, 5, -10, 5, 0, 0);

  endShape(CLOSE);

  // 葉片中間的葉脈
  stroke(#5B9F35);
  strokeWeight(1);
  line(0, 0, -27, -3);

  popMatrix();

  popMatrix();
}


// =====================================
// 7. 前景不規則岩壁
// =====================================
void drawForeground() {
  float shift = frameCount % 100;

  fill(#06376E);

  beginShape();
  vertex(0, 345);

  for (int i = 0; i <= 10; i++) {
    float x = i * 70 - shift;
    float y = 340 + sin(i * 2.5 + frameCount * 0.025) * 12;

    vertex(x, y);
  }

  vertex(600, 400);
  vertex(0, 400);
  endShape(CLOSE);

  // 前景岩石
  fill(#0874AA);

  for (int i = 0; i < 8; i++) {
    float x = i * 90 - shift;

    triangle(x, 355,
             x + 25, 315,
             x + 55, 355);
  }
}

// =====================================
// 8. 洞窟植物
// =====================================
void drawPlants() {
  float shift = frameCount % 120;

  for (int i = 0; i < 7; i++) {
    float x = i * 100 - shift;
    float y = 345;

    drawPlant(x, y);
  }
}

// =====================================
// 9. 植物繪製函式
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

  // 左側葉片
  fill(#18C9A0);
  ellipse(x - 7, y - 20, 15, 7);

  // 右側葉片
  fill(#38E6B4);
  ellipse(x + 5, y - 32, 15, 7);

  // 發光小花
  fill(40, 255, 200, 35);
  ellipse(x + 5, y - 45, 25, 25);

  fill(#80FFE4);
  ellipse(x + 5, y - 45, 7, 7);
}
