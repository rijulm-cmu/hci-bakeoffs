# HCI Design Bakeoffs

Four UI/UX design competitions completed during CMU's 05-391 Designing Human-Centered Software course (Fall 2024). Each bakeoff challenged students to optimize interaction techniques under strict constraints, with performance measured against the class.

## Overview

These projects were built in Processing (Java-based creative coding environment). The goal of each bakeoff was to create the fastest, most accurate interaction design possible within specific parameters. I did well grade-wise on all four, and my final bakeoff came remarkably close (0.01 seconds) to first place in the class competition.

## Bakeoff 1: Pointing

A Fitts' Law study where users must click targets in a 4x4 grid as quickly and accurately as possible. This implementation added visual feedback through highlighted targets and a yellow inner ring to help users distinguish the active button. The challenge was minimizing average selection time while keeping accuracy above 95%.

**Key features:**
- Target highlighting with distinct colors (blue for target, yellow ring for emphasis)
- Red cursor overlay for precise tracking
- Accuracy/time tracking with penalty system

## Bakeoff 2: 4DOF Manipulation

Users manipulate a "LOGO" square to match a destination's position, size, and rotation. This was about designing intuitive controls for simultaneous manipulation of multiple parameters. I implemented direct corner dragging for resizing, and my partners added a rotation handle extending from the square and click-to-drag controls.

**Key features:**
- Corner-based resizing with anchor point preservation
- Draggable rotation handle with visual feedback (turns yellow when active)
- Real-time rotation difference display to help users align precisely
- Coordinate transformation math for proper rotation-aware resizing

## Bakeoff 3: Tiny Typing

A constrained text entry system for a 1-inch square input area (simulating a smartwatch). Users need to type phrases as quickly as possible with minimal errors. My team went with a tap grid layout arranging letters alphabetically with enlarged space and delete buttons.

**Key features:**
- 5-row alphabetical grid (a-z plus space and delete)
- Hover highlighting for visual feedback before selection
- Space and delete buttons are wider for easier targeting
- WPM calculation with error penalty system

## Bakeoff 4: Sensor Madness

The most experimental bakeoff. Users select one of four options and then perform an action, but with a major restriction: the user can not use the touchscreen. The entire interaction uses knocking sounds detected by the microphone and accelerometer shakes. This project used the Ketai library for Android sensor access.

**This one nearly won.** I missed first place by 0.01 seconds per trial.

**Key features:**
- Microphone-based knock detection (1-4 knocks to select options)
- Accelerometer-based shake detection after selection
- Configurable thresholds for different noise environments
- Two-stage interaction: knock to select, shake left or right to confirm

## Tech Stack

- Processing 3 (Java)
- Ketai library (for Android sensors in Bakeoff 4)
- Java AWT Robot class (for cursor manipulation)

## Running the Projects

1. Install [Processing](https://processing.org/download/)
2. For Bakeoff 4, install the Ketai library through Processing's library manager
3. Open the `.pde` files in Processing and click Run

Each folder contains both a `ScaffoldDesign` (starter code) and `FinalPrototype` (my submission).

## Lessons Learned

Working on these bakeoffs taught me that good UI design often comes down to small details. Something as simple as a yellow highlight ring or making a button slightly larger can shave seconds off task completion times. The fourth bakeoff was particularly eye-opening because it forced me to think about interaction modalities beyond traditional touch and click. Designing for sound and motion required completely rethinking what intuitive design truly feels like.
