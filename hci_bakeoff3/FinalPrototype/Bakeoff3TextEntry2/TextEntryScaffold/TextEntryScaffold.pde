// PROTOTYPE 3 - ABC
import java.util.Arrays;
import java.util.Collections;
import java.util.Random;

String[] phrases; //contains all of the phrases
int totalTrialNum = 2; //the total number of phrases to be tested - set this low for testing. Might be ~10 for the real bakeoff!
int currTrialNum = 0; // the current trial number (indexes into trials array above)
float startTime = 0; // time starts when the first letter is entered
float finishTime = 0; // records the time of when the final trial ends
float lastTime = 0; //the timestamp of when the last trial was completed
float lettersEnteredTotal = 0; //a running total of the number of letters the user has entered (need this for final WPM computation)
float lettersExpectedTotal = 0; //a running total of the number of letters expected (correct phrases)
float errorsTotal = 0; //a running total of the number of errors (when hitting next)
String currentPhrase = ""; //the current target phrase
String currentTyped = ""; //what the user has typed so far
final int DPIofYourDeviceScreen = 120; //you will need to look up the DPI or PPI of your device to make sure you get the right scale. Or play around with this value.
final float sizeOfInputArea = DPIofYourDeviceScreen*1; //aka, 1.0 inches square!
PImage watch;
PImage finger;

//Variables for tap grid implementation:
char[][] letterGrid = {
  {'a', 'b', 'c', 'd', 'e', 'f'},
  {'g', 'h', 'i', 'j', 'k', 'l'},
  {'m', 'n', 'o', 'p', 'q', 'r'},
  {'s', 't', 'u', 'v', 'w', 'x'},
  {'y', 'z', '_', '`'}  // last row: y, z, space, delete
};
int[] colsPerRow = {6, 6, 6, 6, 4}; // number of columns in each row
char hoveredLetter = ' '; // track which letter is being hovered/highlighted

//You can modify anything in here. This is just a basic implementation.
void setup()
{
  //noCursor();
  watch = loadImage("watchhand3smaller.png");
  //finger = loadImage("pngeggSmaller.png"); //not using this
  phrases = loadStrings("phrases2.txt"); //load the phrase set into memory
  Collections.shuffle(Arrays.asList(phrases), new Random()); //randomize the order of the phrases with no seed
  //Collections.shuffle(Arrays.asList(phrases), new Random(100)); //randomize the order of the phrases with seed 100; same order every time, useful for testing
 
  orientation(LANDSCAPE); //can also be PORTRAIT - sets orientation on android device
  size(800, 800); //Sets the size of the app. You should modify this to your device's native size. Many phones today are 1080 wide by 1920 tall.
  textFont(createFont("Arial", 20)); //set the font to arial 24. Creating fonts is expensive, so make difference sizes once in setup, not draw
  noStroke(); //my code doesn't use any strokes
}

//You can modify anything in here. This is just a basic implementation.
void draw()
{
  background(255); //clear background
  
   //check to see if the user finished. You can't change the score computation.
  if (finishTime!=0)
  {
    fill(0);
    textAlign(CENTER);
    text("Trials complete!",400,200); //output
    text("Total time taken: " + (finishTime - startTime),400,220); //output
    text("Total letters entered: " + lettersEnteredTotal,400,240); //output
    text("Total letters expected: " + lettersExpectedTotal,400,260); //output
    text("Total errors entered: " + errorsTotal,400,280); //output
    float wpm = (lettersEnteredTotal/5.0f)/((finishTime - startTime)/60000f); //FYI - 60K is number of milliseconds in minute
    text("Raw WPM: " + wpm,400,300); //output
    float freebieErrors = lettersExpectedTotal*.05; //no penalty if errors are under 5% of chars
    text("Freebie errors: " + nf(freebieErrors,1,3),400,320); //output
    float penalty = max(errorsTotal-freebieErrors, 0) * .5f;
    text("Penalty: " + penalty,400,340);
    text("WPM w/ penalty: " + (wpm-penalty),400,360); //yes, minus, because higher WPM is better
    return;
  }
  
  drawWatch(); //draw watch background
  fill(100);
  rect(width/2-sizeOfInputArea/2, height/2-sizeOfInputArea/2, sizeOfInputArea, sizeOfInputArea); //input area should be 1" by 1"
  

  if (startTime==0 & !mousePressed)
  {
    fill(128);
    textAlign(CENTER);
    text("Click to start time!", 280, 150); //display this messsage until the user clicks!
  }

  if (startTime==0 & mousePressed)
  {
    nextTrial(); //start the trials!
  }

  if (startTime!=0)
  {
    //feel free to change the size and position of the target/entered phrases and next button 
    textAlign(LEFT); //align the text left
    fill(128);
    // this part aligns the target and entered phrases so it's easier to check if they're right
    String labelTarget  = "Target:";
    String labelEntered = "Entered:";
    float labelX = 70;
    float labelWidth = max(textWidth(labelTarget), textWidth(labelEntered));
    float phraseX = labelX + labelWidth + 10;
    
    text(labelTarget, labelX, 100);
    text(labelEntered, labelX, 140);
    text(currentPhrase,phraseX, 100);
    text(currentTyped + "|", phraseX, 140);

    //draw very basic next button
    fill(255, 0, 0);
    rect(600, 600, 200, 200); //draw next button
    fill(255);
    text("NEXT > ", 650, 650); //draw next label

    //Tap grid design - draw all letters in a grid
    float gridTop = height/2 - sizeOfInputArea/2;
    float gridLeft = width/2 - sizeOfInputArea/2;
    float rowHeight = sizeOfInputArea / 5; // 5 rows
    
    textAlign(CENTER, CENTER);
    textFont(createFont("Arial", 14));
    
    // Update hovered letter based on mouse position
    hoveredLetter = getLetterAtPosition(mouseX, mouseY);
    
    // Draw each row
    float baseColWidth = sizeOfInputArea / 6.0; // 6 equal slots across
    for (int row = 0; row < letterGrid.length; row++) {
      float y = gridTop + row * rowHeight;

      for (int col = 0; col < letterGrid[row].length; col++) {
        char letter = letterGrid[row][col];

        float x;
        float w;

        if (row == 4) {
          if (col == 0) {
            x = gridLeft + 0 * baseColWidth;
            w = baseColWidth;
          } else if (col == 1) {
            x = gridLeft + 1 * baseColWidth;
            w = baseColWidth;
          } else if (col == 2) {
            x = gridLeft + 2 * baseColWidth;
            w = 2 * baseColWidth;
          } else {
            x = gridLeft + 4 * baseColWidth;
            w = 2 * baseColWidth;
          }
        } else {
          w = baseColWidth;
          x = gridLeft + col * baseColWidth;
        }

        // Highlight if hovered
        if (letter == hoveredLetter && mousePressed) {
          fill(255, 200, 0); // yellow highlight
        } else if (letter == hoveredLetter) {
          fill(150, 150, 200); // light blue hover
        } else {
          fill(60, 60, 80); // dark background
        }

        rect(x + 2, y + 2, w - 4, rowHeight - 4, 5); // button with padding

        // Draw label
        fill(255);
        String displayChar;
        if (letter == '_') {
          displayChar = "SP";
        } else if (letter == '`') {
          displayChar = "DEL";
        } else {
          displayChar = "" + letter;
        }
        text(displayChar, x + w/2, y + rowHeight/2);
      }
    }
    
    textFont(createFont("Arial", 20)); // reset font size
  }
 
 
  //drawFinger(); //no longer needed as we'll be deploying to an actual touschreen device
}

//Helper function for hit testing
boolean didMouseClick(float x, float y, float w, float h) //simple function to do hit testing
{
  return (mouseX > x && mouseX<x+w && mouseY>y && mouseY<y+h); //check to see if it is in button bounds
}

//Get which letter is at a given position (for hover/click detection)
char getLetterAtPosition(float mx, float my) {
  float gridTop = height/2 - sizeOfInputArea/2;
  float gridLeft = width/2 - sizeOfInputArea/2;
  float rowHeight = sizeOfInputArea / 5;
  
  // Check if mouse is within the input area
  if (mx < gridLeft || mx > gridLeft + sizeOfInputArea ||
      my < gridTop || my > gridTop + sizeOfInputArea) {
    return ' '; // not hovering over any letter
  }
  
  // Determine which row
  int row = (int)((my - gridTop) / rowHeight);
  if (row < 0 || row >= letterGrid.length) {
    return ' ';
  }
  
  // Draw each row
  float baseColWidth = sizeOfInputArea / 6.0;
  float relX = mx - gridLeft;

  if (row == 4) {
    if (relX < 0 || relX > sizeOfInputArea) {
      return ' ';
    }

    if (relX < 1 * baseColWidth) {
      return 'y';
    } else if (relX < 2 * baseColWidth) {
      return 'z';
    } else if (relX < 4 * baseColWidth) {
      return '_';
    } else {
      return '`';
    }
  } else {
    int col = (int)(relX / baseColWidth);
    if (col < 0 || col >= letterGrid[row].length) {
      return ' ';
    }
    return letterGrid[row][col];
  }
}

//Tap grid implementation for mouse interaction
void mousePressed()
{
  //Check if tapping on a letter in the grid
  char tappedLetter = getLetterAtPosition(mouseX, mouseY);
  
  if (tappedLetter != ' ') // if tapped on a valid letter
  {
    if (tappedLetter == '_') //if space
      currentTyped += " ";
    else if (tappedLetter == '`' && currentTyped.length() > 0) //if delete
      currentTyped = currentTyped.substring(0, currentTyped.length() - 1);
    else if (tappedLetter != '`') //regular letter
      currentTyped += tappedLetter;
  }
  
  //You are allowed to have a next button outside the 1" area
  else if (didMouseClick(600, 600, 200, 200)) //check if click is in next button
  {
    nextTrial(); //if so, advance to next trial
  }
}


void nextTrial()
{
  if (currTrialNum >= totalTrialNum) //check to see if experiment is done
    return; //if so, just return

  if (startTime!=0 && finishTime==0) //in the middle of trials
  {
    System.out.println("==================");
    System.out.println("Phrase " + (currTrialNum+1) + " of " + totalTrialNum); //output
    System.out.println("Target phrase: " + currentPhrase); //output
    System.out.println("Phrase length: " + currentPhrase.length()); //output
    System.out.println("User typed: " + currentTyped); //output
    System.out.println("User typed length: " + currentTyped.length()); //output
    System.out.println("Number of errors: " + computeLevenshteinDistance(currentTyped.trim(), currentPhrase.trim())); //trim whitespace and compute errors
    System.out.println("Time taken on this trial: " + (millis()-lastTime)); //output
    System.out.println("Time taken since beginning: " + (millis()-startTime)); //output
    System.out.println("==================");
    lettersExpectedTotal+=currentPhrase.trim().length();
    lettersEnteredTotal+=currentTyped.trim().length();
    errorsTotal+=computeLevenshteinDistance(currentTyped.trim(), currentPhrase.trim());
  }

  //probably shouldn't need to modify any of this output / penalty code.
  if (currTrialNum == totalTrialNum-1) //check to see if experiment just finished
  {
    finishTime = millis();
    System.out.println("==================");
    System.out.println("Trials complete!"); //output
    System.out.println("Total time taken: " + (finishTime - startTime)); //output
    System.out.println("Total letters entered: " + lettersEnteredTotal); //output
    System.out.println("Total letters expected: " + lettersExpectedTotal); //output
    System.out.println("Total errors entered: " + errorsTotal); //output

    float wpm = (lettersEnteredTotal/5.0f)/((finishTime - startTime)/60000f); //FYI - 60K is number of milliseconds in minute
    float freebieErrors = lettersExpectedTotal*.05; //no penalty if errors are under 5% of chars
    float penalty = max(errorsTotal-freebieErrors, 0) * .5f;
    
    System.out.println("Raw WPM: " + wpm); //output
    System.out.println("Freebie errors: " + freebieErrors); //output
    System.out.println("Penalty: " + penalty);
    System.out.println("WPM w/ penalty: " + (wpm-penalty)); //yes, minus, becuase higher WPM is better
    System.out.println("==================");

    currTrialNum++; //increment by one so this mesage only appears once when all trials are done
    return;
  }

  if (startTime==0) //first trial starting now
  {
    System.out.println("Trials beginning! Starting timer..."); //output we're done
    startTime = millis(); //start the timer!
  } 
  else
    currTrialNum++; //increment trial number

  lastTime = millis(); //record the time of when this trial ended
  currentTyped = ""; //clear what is currently typed preparing for next trial
  currentPhrase = phrases[currTrialNum]; // load the next phrase!
  //currentPhrase = "abc"; // uncomment this to override the test phrase (useful for debugging)
}

//probably shouldn't touch this - should be same for all teams.
void drawWatch()
{
  float watchscale = DPIofYourDeviceScreen/138.0; //normalizes the image size
  pushMatrix();
  translate(width/2, height/2);
  scale(watchscale);
  imageMode(CENTER);
  image(watch, 0, 0);
  popMatrix();
}

//probably shouldn't touch this - should be same for all teams.
void drawFinger()
{
  float fingerscale = DPIofYourDeviceScreen/150f; //normalizes the image size
  pushMatrix();
  translate(mouseX, mouseY);
  scale(fingerscale);
  imageMode(CENTER);
  image(finger,52,341);
  if (mousePressed)
     fill(0);
  else
     fill(255);
  ellipse(0,0,5,5);

  popMatrix();
  }
  

//=========SHOULD NOT NEED TO TOUCH THIS METHOD AT ALL!==============
int computeLevenshteinDistance(String phrase1, String phrase2) //this computers error between two strings
{
  int[][] distance = new int[phrase1.length() + 1][phrase2.length() + 1];

  for (int i = 0; i <= phrase1.length(); i++)
    distance[i][0] = i;
  for (int j = 1; j <= phrase2.length(); j++)
    distance[0][j] = j;

  for (int i = 1; i <= phrase1.length(); i++)
    for (int j = 1; j <= phrase2.length(); j++)
      distance[i][j] = min(min(distance[i - 1][j] + 1, distance[i][j - 1] + 1), distance[i - 1][j - 1] + ((phrase1.charAt(i - 1) == phrase2.charAt(j - 1)) ? 0 : 1));

  return distance[phrase1.length()][phrase2.length()];
}
