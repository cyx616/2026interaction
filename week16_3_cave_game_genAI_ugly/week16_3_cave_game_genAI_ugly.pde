//week16_3_cave_game_genAI_ugly
//我想模仿皮克敏,地下洞窟的移動,有多層的景會往後移
//我利用Processing先寫出了背景、皮克敏、前景層
//程式如下,幫我看看,如何修改前景層, 不要太單調。
//最好加上函式包起來,讓void draw() 不要太多行。

//修改自week16_2_cave_game_many_layers_noise
//生成的程式碼:
void setup() {
  size(600, 400);
}

void draw() {
  background(#0646C4);

  drawBackground();  // 遠景
  drawPikmin();      // 皮克敏角色
  drawForeground();  // 前景
}

// =================================
// 遠方背景：移動較慢
// =================================
void drawBackground() {
  fill(#675AFF);

  float shift2 = frameCount % 350 / 5.0;

  for (int i = 0; i < 10; i++) {
    rect(i * 70 - shift2, 150, 40, 150);
  }
}

// =================================
// 皮克敏角色
// =================================
void drawPikmin() {
  noStroke();

  fill(#FF0818);
  ellipse(250, 250, 18, 38);

  fill(#FFDD2E);
  ellipse(220, 250, 18, 38);

  fill(#0017FF);
  ellipse(190, 250, 18, 38);

  fill(#D502E5);
  ellipse(160, 250, 23, 43);
}

// =================================
// 前景：不規則洞窟地面
// =================================
void drawForeground() {
  float shift = frameCount % 70;

  // 深色洞窟地面
  fill(#231C74);
  beginShape();
  vertex(0, 270);

  for (int i = 0; i <= 10; i++) {
    float x = i * 70 - shift;
    float y = 265 + sin(radians(i * 45 + frameCount * 2)) * 12;
    vertex(x, y);
  }

  vertex(600, 400);
  vertex(0, 400);
  endShape(CLOSE);

  // 地面上的岩石
  drawRocks(shift);

  // 閃亮的水晶
  drawCrystals(shift);
}

// =================================
// 岩石
// =================================
void drawRocks(float shift) {
  fill(#514B9C);

  for (int i = 0; i < 10; i++) {
    float x = i * 80 - shift;
    ellipse(x, 300, 35, 22);
    ellipse(x + 15, 292, 20, 18);
  }
}

// =================================
// 水晶
// =================================
void drawCrystals(float shift) {
  fill(#48D9FF);

  for (int i = 0; i < 8; i++) {
    float x = i * 100 - shift;

    triangle(
      x, 285,
      x + 10, 250,
      x + 20, 285
    );
  }
}
