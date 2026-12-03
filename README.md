# Space Invaders

A classic Space Invaders arcade-style game developed in x86 Assembly using MASM and the Irvine32 library.

Defend against waves of incoming invaders, shoot enemy ships, earn points, and try to survive!

## About the Game

Space Invaders is a console-based recreation of the classic arcade game. The player controls a spaceship at the bottom of the screen and must eliminate the invading enemies while avoiding incoming enemy fire.

The project was developed using 32-bit x86 Assembly (MASM) in Microsoft Visual Studio.

## Features

- **Player Movement:** Move your spaceship left and right across the screen.
- **Shooting Mechanics:** Fire bullets to eliminate incoming invaders.
- **Enemy Movement:** Invaders move across the screen and change direction when reaching the boundaries.
- **Enemy Shooting:** Invaders periodically fire bullets toward the player.
- **Collision Detection:** Detect collisions between player bullets and invaders, as well as enemy bullets and the player.
- **Scoring System:** Earn points by eliminating invaders.
- **Lives System:** Lose lives when hit by enemy bullets.
- **Victory and Game Over Screens:** Win by eliminating all invaders or lose when your lives run out.
- **Visual Effects:** Colored graphics and explosion effects distinguish game objects and enhance gameplay.
- **Sound Effects:** Audio feedback for shooting, enemy movement, enemy destruction, victory, and game over.
- **Replay Functionality:** Play another round after completing a game.

## Screenshots

<!-- Add screenshots of your game here -->

### Gameplay
<img width="1726" height="918" alt="image" src="https://github.com/user-attachments/assets/62bf59e9-9df6-4ccd-9d31-d8cec45ecf87" />

### Start Screen
<img width="863" height="461" alt="Screenshot 2026-12-02 220806" src="https://github.com/user-attachments/assets/c15cc8be-0a3a-4131-906f-b80158153764" />

### Victory Screen
<img width="1735" height="930" alt="image" src="https://github.com/user-attachments/assets/68501ead-861e-4cbb-ab87-53d60d4503fc" />


### Game Over Screen
<img width="865" height="464" alt="Screenshot 2026-12-02 220708" src="https://github.com/user-attachments/assets/4a95e860-760d-44c2-8856-c88a5866dc29" />



## Download and Installation

### Download the Game 

[**Download Space Invaders for Windows v2.0**](https://github.com/melon-117/Contest-2-project/releases/tag/v2.0)

1. Download Space_Invaders_v2.0_Windows.zip from the GitHub Releases page.
2. Extract the ZIP file.
3. Open the extracted Space_Invaders_v2.0 folder.
4. Double-click Space_Invaders.exe to start playing.

### System Requirements

- Windows operating system
- 64-bit Windows or Windows capable of running 32-bit applications
- Keyboard

## Controls

| Key | Action |
|---|---|
| A / Left Arrow | Move Left |
| D / Right Arrow | Move Right |
| Spacebar | Shoot |
| Q | Quit Game |

## Technologies Used

- **Assembly Language:** 32-bit x86 MASM
- **IDE:** Microsoft Visual Studio
- **Library:** Irvine32
- **Platform:** Windows

## Building from Source

To build the game from source, you will need:

- Microsoft Visual Studio
- MASM (Microsoft Macro Assembler)
- Irvine32 library
- Win32 build configuration

### Build Instructions

1. Clone or download this repository.
2. Open `Space_Invaders.sln` in Visual Studio.
3. Make sure the MASM build customization is installed.
4. Configure the project for **Release | Win32**.
5. Configure the Irvine32 include and library directories for your local installation.
6. Under **Linker → Advanced**, set **Image Has Safe Exception Handlers** to **No (/SAFESEH:NO)**.
7. Build the solution.
8. Run the generated executable.

## Contributors

Developed as a collaborative programming project.

- [Melon-117]
- [Endrf]

