// Final Prototype - tabletop version
// do ctrl + f and type CAN CHANGE to find variables that can be tweaked based on the room

import java.util.ArrayList;
import java.util.Collections;
import ketai.sensors.*;

KetaiSensor sensor;
KetaiAudioInput mic;
short[] micData;

float currentMaxAmp = 0;
float currentRMSAmp = 0;
float peakMaxAmp = 0;
float loudThreshold = 15000; // CAN CHANGE: increase if the room is too loud, or decrease if knocks aren't heard. baseline = 12000

boolean tapBurstActive = false;
int tapCount = 0;
int tapLastSpikeTime = 0;
int tapGapThreshold = 500; // CAN CHANGE: decrease for faster knocks, or increase if users are knocking too slow. baseline = 300

boolean hasStarted = false; 
boolean reportedTime = false;

boolean stage2Active = false; 
int choose4target = -1;


private class Target
{
  int target = 0;
  int action = 0;
}

int trialCount = 3; //this will be set higher for the bakeoff
int trialIndex = 0;
ArrayList<Target> targets = new ArrayList<Target>();

int startTime = 0; // time starts when the first click is captured
int finishTime = 0; //records the time of the final click
boolean userDone = false;
int countDownTimerWait = 0;

void setup() {
  size(720, 1560);
  frameRate(60);
  orientation(PORTRAIT);
   
  sensor = new KetaiSensor(this);
  sensor.start();

  mic = new KetaiAudioInput(this);
  mic.start();
  
  rectMode(CENTER);
  textFont(createFont("Arial", 40));
  textAlign(CENTER);

  for (int i=0; i<trialCount; i++)  //don't change this random generation code!
  {
    Target t = new Target();
    t.target = ((int)random(1000))%4;
    t.action = ((int)random(1000))%2;
    targets.add(t);
    println("created target with " + t.target + "," + t.action);
  }

  Collections.shuffle(targets); // randomize the order of the button;
}

void draw() {
  int index = trialIndex;
  float topMargin = height * 0.25;
  float bottomMargin = height * 0.75;
  float contentCenterY = (topMargin + bottomMargin) / 2.0;


  background(80);
  if (!hasStarted) {
    float btnW = 300;
    float btnH = 160;
    float btnX = width/2;
    float btnY = contentCenterY;
    
    fill(#00ff99); // green
    stroke(0);
    strokeWeight(8);
    rect(btnX, btnY, btnW, btnH, 40);
  
    fill(0);
    textSize(48);
    text("START", btnX, btnY + 16);
  
    return;
  }

  countDownTimerWait--;
  
  if (!userDone) {
    updateStage1Selection();
  }

  if (startTime == 0)
    startTime = millis();

  if (index>=targets.size() && !userDone)
  {
    userDone=true;
    finishTime = millis();
  }

  if (userDone)
  {
    if (!reportedTime) { // just so i can copy paste values during the bakeoff
      float avg = (finishTime - startTime) / 1000f / trialCount;
      println("**********");
      println(nfc(avg, 2));
      println("**********");
      reportedTime = true;
    }
    fill(255);
    textSize(48);
    text("User completed " + trialCount + " trials", width/2, height/5);
    text("User took " + nfc((finishTime-startTime)/1000f/trialCount, 2) + "s\nper target", width/2, height/4);
    textSize(24);
    return;
  }

  
  strokeWeight(15);
  
  float buttonSize = 140;
  float spacing = (width - 4 * buttonSize) / 5;
  float firstCenterX = spacing + buttonSize / 2;
  float buttonY = bottomMargin - buttonSize / 2 - 10;

  
  for (int i = 0; i < 4; i++) {
    float buttonX = firstCenterX + i * (buttonSize + spacing);
  
    if (choose4target >= 0 && i == choose4target) stroke(255, 0, 0);
    else noStroke();
  
    if (targets.get(index).target == i) fill(0, 255, 0);
    else fill(180, 180, 180);
  
    rect(buttonX, buttonY, buttonSize, buttonSize);
  
    fill(0);
    textSize(48);
    text(str(i + 1), buttonX, buttonY + 16);
  
    fill(255);
  }



  fill(255);//white
  textSize(48);
  text("Trial " + (index+1) + " of " +trialCount, width/2, topMargin);
  
  textSize(48);
  if (!stage2Active) { 
    text("Knock loudly\n1 to 4 times\nto choose\nan option.", width/2, contentCenterY - 80);
  } else {
    text("DRAG PHONE\nTO THE SIDE", width/2, contentCenterY - 80);
    textSize(96);
    if (targets.get(index).action == 0) text("<--------", width/4, contentCenterY + 80);
    else text("-------->", 3*width/4, contentCenterY + 40);
  }


  textSize(24);
}


void onAccelerometerEvent(float x, float y, float z)
{
  if (!hasStarted) return;
  y = y + 0; z = z + 0; // just so processing doesn't tell me im not using these

  if (userDone || trialIndex>=targets.size()) return;

  Target t = targets.get(trialIndex);
  if (t==null) return;
  
  if (!stage2Active) return;

  float shakeThreshold = 1;  // CAN CHANGE: Lower val = Higher sens. For table use, decrease this to 1-3. For handheld, increase to 6-8.

  if (countDownTimerWait >= 0) return;
  if (abs(x) < shakeThreshold) return;

  int attemptedAction;
  if (x < 0) {
    attemptedAction = 0; 
    println("Detected shake LEFT, x = " + x);
  } else {
    attemptedAction = 1;
    println("Detected shake RIGHT, x = " + x);
  }

  if (t.target == choose4target && attemptedAction == t.action) {
    println("Correct option and correct shake direction");
    trialIndex++;
    choose4target = -1;
  } else {
      println("Incorrect combination");
      if (trialIndex > 0) {
        trialIndex--;
      }
      choose4target = -1;
  }

  stage2Active = false;
  tapBurstActive = false;
  tapCount = 0;
  tapLastSpikeTime = 0;
  countDownTimerWait = 30;
}

void onAudioEvent(short[] data) {
  if (!hasStarted || userDone || stage2Active) return;
  micData = data;
  float maxA = 0;
  double sumSq = 0;

  for (int i = 0; i < micData.length; i++) {
    float v = micData[i];
    float av = abs(v);
    if (av > maxA) maxA = av;
    sumSq += v * (double)v;
  }

  float rms = 0;
  if (micData.length > 0) {
    rms = (float)Math.sqrt(sumSq / micData.length);
  }

  currentMaxAmp = maxA;
  currentRMSAmp = rms;
  if (maxA > peakMaxAmp) peakMaxAmp = maxA;

  if (maxA > loudThreshold) {
    if (!tapBurstActive) {
      tapBurstActive = true;
      tapCount = 1;
    } else {
      tapCount++;
    }
    tapLastSpikeTime = millis();
    if (!userDone || !reportedTime) println("LOUD TAP: maxAmp = " + maxA + " tapsInBurst = " + tapCount); // debug
  }
}


void updateStage1Selection() {
  int index = trialIndex;
  if (index >= targets.size() || userDone) return;
  if (stage2Active) return; // :(
  if (!tapBurstActive) return;

  int now = millis();
  if (now - tapLastSpikeTime > tapGapThreshold) {
    int taps = tapCount;

    if (taps <= 0) {
      tapBurstActive = false;
      tapCount = 0;
      return;
    }

    int selected = taps - 1;
    if (selected < 0) selected = 0;
    if (selected > 3) selected = 3;

    choose4target = selected;
    stage2Active = true;

    tapBurstActive = false;
    tapCount = 0;
  }
}

void mousePressed() { // for the start button
  if (!hasStarted) {
    float topMargin = height * 0.25;
    float bottomMargin = height * 0.75;
    float contentCenterY = (topMargin + bottomMargin) / 2.0;
    float btnW = 300;
    float btnH = 160;
    float btnX = width/2;
    float btnY = contentCenterY;

    if (mouseX > btnX - btnW/2 && mouseX < btnX + btnW/2 && mouseY > btnY - btnH/2 && mouseY < btnY + btnH/2) {
      hasStarted = true;
      startTime = 0;
      trialIndex = 0;
      userDone = false;
      choose4target = -1;
      stage2Active = false;
      tapBurstActive = false;
      tapCount = 0;
      reportedTime = false;
      countDownTimerWait = 0;
    }
  }
}
