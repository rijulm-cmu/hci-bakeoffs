// PROTOTYPE 3
import java.util.ArrayList;
import java.util.Collections;

int trialCount = 10; //this will be set higher for the bakeoff
final float screenPPI = 126; //what is the Pixels Per Inch of the screen you are using

//these are variables you should probably leave alone
int index = 0; //starts at zero-ith trial
float windowPadding = 0; //some padding from the sides of window, set later
int trialIndex = 0; //what trial are we on
int errorCount = 0;  //used to keep track of errors
float errorPenalty = 0.5f; //for every error, add this value to mean time
int startTime = 0; // time starts when the first click is captured
int finishTime = 0; //records the time of the final click
boolean userDone = false; //is the user done

//These variables are for my example design. Your input code should modify/replace these!
float logoX = 500; //global variable for the X position of the logo
float logoY = 500; //global variable for the Y position of the logo
float logoS = 50f; //global variable for the Size position of the logo
float logoR = 0; //global variable for the Rotation position of the logo

// added these cause it would submit when i was resizing sometimes
boolean pressedOnSubmit = false;
boolean resizingDrag = false;

//Variables for rotation handle dragging
boolean isDraggingRotation = false;
float dragStartX = 0;
float dragStartRotation = 0;
float rotationSensitivity = 0.8f; // degrees per pixel

//Variables for dragging square
boolean isDraggingSquare = false;
float dragOffSetX = 0;
float dragOffSetY = 0;



PFont smallFont;
PFont largeFont;

final float CORNER_HIT = 15;
int activeCorner = -1;        // 0 TL, 1 TR, 2 BR, 3 BL, -1 none/placeholder
int sx = 0, sy = 0;
float anchorX = 0, anchorY = 0;

final float LOGO_MIN = inchToPix(0.25f);
final float LOGO_MAX = inchToPix(4.0f);

private class Destination
{
  float x = 0; //the X position of this destination square
  float y = 0; //the Y position of this destination square
  float s = 0; //the Size position of this destination square
  float r = 0;//the Rotation position of this destination square
}

ArrayList<Destination> destinations = new ArrayList<Destination>();

void setup() {
  size(1200, 800);
  rectMode(CENTER);
  largeFont = createFont("Arial", inchToPix(.3f)); //sets the font to Arial that is 0.3" tall
  smallFont = createFont("Arial", inchToPix(.1f)); //sets the font to Arial that is 0.3" tall

  textAlign(CENTER);
  rectMode(CENTER); //draw rectangles not from upper left, but from the center outwards

  //Don't change this!
  windowPadding = inchToPix(2f); //stops destination squares generating with centers/corners outside this area

  //create a bunch of random destination squares. Don't change this!
  for (int i=0; i<trialCount; i++)
  {
    Destination d = new Destination();
    d.x = random(windowPadding, width-windowPadding); //set a random x with some padding
    d.y = random(windowPadding, height-windowPadding); //set a random y with some padding
    d.r = random(0, 360); //random rotation between 0 and 360
    d.s = inchToPix((float)random(1, 12)/4.0f); //increasing size from 0.25" up to 3.0"
    destinations.add(d);
    println("created destination with values: " + d.x + "," + d.y + "," + d.r + "," + d.s);
  }

  Collections.shuffle(destinations); // randomize the order of the button; don't change this.
}

// my helpers (not in scaffold)
// abs points mean coordinates on the screen with respect to nothing
// rel points mean coordinates with respect to the logo center
void absToRel(float wx, float wy, float[] outXY) {
  float dx = wx - logoX, dy = wy - logoY;
  float th = -radians(logoR);
  float c = cos(th), s = sin(th);
  outXY[0] = dx*c - dy*s;
  outXY[1] = dx*s + dy*c;
}

int opp(int idx) {
  return (idx + 2) % 4;
}

void signsFor(int idx) {
  if (idx == 0 || idx == 3) {
    sx = -1;
  } else {
    sx = 1;
  }

  if (idx == 0 || idx == 1) {
    sy = -1;
  } else {
    sy = 1;
  }
}

void draw() {
  background(40); //background is dark grey. Can't change this.
  noStroke();

  //next two lines are just for testing if your PPI is set correctly. It should be 1x1" on your screen if correct. This can be removed for the Bakeoff.
  //fill(200, 200, 200);
  //rect(width/2, height/2, inchToPix(1f), inchToPix(1f));

  fill(200);
  textFont(largeFont);
  //shouldn't really modify this printout code unless there is a really good reason to
  if (userDone)
  {
    text("User completed " + trialCount + " trials", width/2, inchToPix(.4f));
    text("User had " + errorCount + " error(s)", width/2, inchToPix(.4f)*2);
    text("User took " + (finishTime-startTime)/1000f/trialCount + " sec per destination", width/2, inchToPix(.4f)*3);
    text("User took " + ((finishTime-startTime)/1000f/trialCount+(errorCount*errorPenalty)) + " sec per destination inc. penalty", width/2, inchToPix(.4f)*4);
    return;
  }

  //===========DRAW DESTINATION SQUARES=================
  for (int i=trialIndex; i<trialCount; i++) // reduces over time
  {
    pushMatrix();
    Destination d = destinations.get(i); //get destination trial
    translate(d.x, d.y); //center the drawing coordinates to the center of the destination trial
    rotate(radians(d.r)); //rotate around the origin of the destination trial
    noFill();
    strokeWeight(3f);
    if (trialIndex==i)
      stroke(255, 0, 0, 192); //set color to semi translucent
    else
      stroke(128, 128, 128, 128); //set color to semi translucent
    rect(0, 0, d.s, d.s);
    popMatrix();
  }

  //===========DRAW LOGO SQUARE=================
  pushMatrix();
  translate(logoX, logoY); //translate draw center to the center oft he logo square
  rotate(radians(logoR)); //rotate using the logo square as the origin
  noStroke();
  fill(60, 60, 192, 192);
  rect(0, 0, logoS, logoS);
  fill(255);
  textFont(smallFont);
  text("LOGO", 0, 0);
  popMatrix();
  
  //===========DRAW ROTATION HANDLE=================
  drawRotationHandle();
  //===========CHECK ROTATION MATCH=================
  Destination currentTarget = destinations.get(trialIndex);
  double rotationDiff = calculateDifferenceBetweenAngles(currentTarget.r, logoR);
  if (rotationDiff <= 5) {
    fill(0, 255, 0); // green success
    textFont(largeFont);
    text("ROTATION MATCHED!", width/2, inchToPix(1.2f));
  }

  //===========DRAW EXAMPLE CONTROLS=================
  fill(255);
  textFont(largeFont);
  scaffoldControlLogic(); //you are going to want to replace this!
  text("Trial " + (trialIndex+1) + " of " +trialCount, width/2, inchToPix(.8f));

  //===========HANDLE ROTATION DRAGGING=================
  if (isDraggingRotation) {
    //calculate the diff between mousex and currmousex
    float diffX = mouseX - dragStartX;
    logoR = dragStartRotation + (diffX * rotationSensitivity);
  }
}

//draw rotation handle
void drawRotationHandle() {
  float handleLength = logoS/2 + inchToPix(.3f);
  float handleX = logoX + cos(radians(logoR - 90)) * handleLength;
  float handleY = logoY + sin(radians(logoR - 90)) * handleLength;
  float handleSize = inchToPix(.25f);
  
  // draw connecting line
  stroke(255, 255, 255, 150);
  strokeWeight(2);
  line(logoX, logoY, handleX, handleY);
  
  // actual handle
  noStroke();
  if (isDraggingRotation) {
    fill(255, 255, 0, 200); // yellow when dragging
  } else if (dist(mouseX, mouseY, handleX, handleY) < handleSize/2) {
    fill(100, 200, 255, 200); // lighter blue when hovering
  } else {
    fill(150, 150, 255, 200); // blue normally
  }
  ellipse(handleX, handleY, handleSize, handleSize);
  
}

//check if mouse is over the rotation handle
boolean isOverRotationHandle() {
  float handleDistance = logoS/2 + inchToPix(.3f);
  float handleX = logoX + cos(radians(logoR - 90)) * handleDistance;
  float handleY = logoY + sin(radians(logoR - 90)) * handleDistance;
  float handleSize = inchToPix(.25f);
  
  return dist(mouseX, mouseY, handleX, handleY) < handleSize/2;
}

//check if mouse is trying to drag the rotation square
boolean mouseInLogoSquare() {
  // Translate mouse coordinates to logo-centered coordinate system
  float dx = mouseX - logoX;
  float dy = mouseY - logoY;
  
  // Rotate the mouse coordinates by the negative of the logo's rotation
  float angle = -radians(logoR);
  float rotatedX = dx * cos(angle) - dy * sin(angle);
  float rotatedY = dx * sin(angle) + dy * cos(angle);
  
  // Check if the rotated coordinates are within the square bounds
  float halfSize = logoS / 2;
  return abs(rotatedX) <= halfSize && abs(rotatedY) <= halfSize;
}

//my example design for control, which is a terrible design
void scaffoldControlLogic()
{
  Destination currentTarget = destinations.get(trialIndex);
  float targetR = currentTarget.r;
  
  // 4 equivalent angles (0°, 90°, 180°, 270°)
  float[] equivalentAngles = {targetR % 360, (targetR + 90) % 360, (targetR + 180) % 360, (targetR + 270) % 360};
  float closestAngle = equivalentAngles[0];
  float minDiff = 360;
  
  for (float angle : equivalentAngles) {
    float diff = abs(angle - (logoR % 360));
    if (diff > 180) diff = 360 - diff;
    if (diff < minDiff) {
      minDiff = diff;
      closestAngle = angle;
    }
  }
  
  //display how many more degrees do we need
  fill(255, 200, 0);
  textFont(largeFont);
  text("Rotation: " + nf(minDiff, 0, 1) + "° to go", width/2, inchToPix(1.5f));
  
  fill(255);
   // Draw Submit Button
   fill(0,255,0);
   text("submit", width/2, height-inchToPix(.4f));
   fill(255);
}

void mousePressed() {
  if (startTime == 0) {
    startTime = millis();
    println("time started!");
  }

  //pressedOnSubmit = (dist(width/2, height/2, mouseX, mouseY) < inchToPix(1f));
  pressedOnSubmit = (dist(width/2, height, mouseX, mouseY)<inchToPix(.8f));

  float[] lm = new float[2];
  absToRel(mouseX, mouseY, lm);
  float h = logoS/2f;

  float[][] corners = { {-h, -h}, {+h, -h}, {+h, +h}, {-h, +h} };
  activeCorner = -1;
  for (int i = 0; i < 4; i++) {
    if (abs(lm[0] - corners[i][0]) <= CORNER_HIT && abs(lm[1] - corners[i][1]) <= CORNER_HIT) {
      activeCorner = i;
      break;
    }
  }
  if (activeCorner != -1) {
    resizingDrag = true;
    signsFor(activeCorner);
    int oi = opp(activeCorner);
    int osx = (oi==0 || oi==3) ? -1 : 1;
    int osy = (oi==0 || oi==1) ? -1 : 1;
    float th = radians(logoR), c = cos(th), s = sin(th);
    float axLocal = osx*h, ayLocal = osy*h;
    anchorX = logoX + (axLocal*c - ayLocal*s);
    anchorY = logoY + (axLocal*s + ayLocal*c);
    return;
  } else {
    resizingDrag = false;
  }
 
  // check if clicking on rotation handle
  if (isOverRotationHandle()) {
    isDraggingRotation = true;
    dragStartX = mouseX;
    dragStartRotation = logoR;
  }
  
  // Check if clicking on logo square 
  if (mouseInLogoSquare()) {
    isDraggingSquare = true;
    dragOffSetX = logoX - mouseX;
    dragOffSetY = logoY - mouseY;
    return; // Exit early to prevent other interactions
  }
  
}

void mouseDragged() {
    
  // Handle logo dragging
  if (isDraggingSquare) {
    logoX = mouseX + dragOffSetX;
    logoY = mouseY + dragOffSetY;
    return; // Exit early
  }

  if (activeCorner == -1) return; // shouldn't happen
  // I HATE VECTORS!!!
  float vx = mouseX - anchorX, vy = mouseY - anchorY;
  float th = -radians(logoR), c = cos(th), s = sin(th);
  float vxl = vx*c - vy*s;
  float vyl = vx*s + vy*c;

  float dot = vxl*sx + vyl*sy;
  float newS = constrain(dot/2f, LOGO_MIN, LOGO_MAX);

  // new center is midpt between the anchor and corner
  float h = newS/2f;
  float dxLocal = sx*h, dyLocal = sy*h;
  float cxOff =  dxLocal*cos(radians(logoR)) - dyLocal*sin(radians(logoR));
  float cyOff =  dxLocal*sin(radians(logoR)) + dyLocal*cos(radians(logoR));

  logoX = anchorX + cxOff;
  logoY = anchorY + cyOff;
  logoS = newS;
}

void mouseReleased() {
  activeCorner = -1;
  resizingDrag = false;
  
  // Release rotation drag
  if (isDraggingRotation) {
    isDraggingRotation = false;
    return; // Don't submit when releasing rotation
  }
  if (isDraggingSquare) {
    isDraggingSquare = false;
    return;
  }

  boolean releaseOnSubmit = (dist(width/2, height, mouseX, mouseY)<inchToPix(.8f));
  if (pressedOnSubmit && releaseOnSubmit) {
    if (userDone==false && !checkForSuccess()) errorCount++;
    trialIndex++;
    if (trialIndex==trialCount && userDone==false) {
      userDone = true; finishTime = millis();
    }
  }

  pressedOnSubmit = false;
}

//probably shouldn't modify this, but email me if you want to for some good reason.
public boolean checkForSuccess()
{
  Destination d = destinations.get(trialIndex);	
  boolean closeDist = dist(d.x, d.y, logoX, logoY)<inchToPix(.05f); //has to be within +-0.05"
  boolean closeRotation = calculateDifferenceBetweenAngles(d.r, logoR)<=5;
  boolean closeSize = abs(d.s - logoS)<inchToPix(.1f); //has to be within +-0.1"	

  println("Close Enough Distance: " + closeDist + " (logo X/Y = " + d.x + "/" + d.y + ", destination X/Y = " + logoX + "/" + logoY +")");
  println("Close Enough Rotation: " + closeRotation + " (rot dist="+calculateDifferenceBetweenAngles(d.r, logoR)+")");
  println("Close Enough Size: " +  closeSize + " (logo Z = " + d.s + ", destination Z = " + logoS +")");
  println("Close enough all: " + (closeDist && closeRotation && closeSize));

  return closeDist && closeRotation && closeSize;
}

//utility function I include to calc diference between two angles
double calculateDifferenceBetweenAngles(float a1, float a2)
{
  double diff=abs(a1-a2);
  diff%=90;
  if (diff>45)
    return 90-diff;
  else
    return diff;
}

//utility function to convert inches into pixels based on screen PPI
float inchToPix(float inch)
{
  return inch*screenPPI;
}
