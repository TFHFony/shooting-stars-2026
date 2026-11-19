# Shooting Stars 2026 — Manual

A game for the MSX2 by **FONY**.

![Title screen](docs/title.png)

## What is it about?

Stars fall down from space. You steer a small spacecraft and catch them in its dish.
Each of the **21 levels** gives you a mission: catch a number of stars within a time limit.
It gets harder from level to level: the stars fall faster, wave or zigzag on their way down, more of them fall at the same time,
and bombs and stars of the wrong colour show up that you must **not** catch.

## System requirements

- An **MSX2**, MSX2+ or MSX turbo R (or an emulator such as openMSX).
- The game runs on both **50 Hz (PAL)** and **60 Hz (NTSC)** machines and plays at the same speed on both.
- It comes as a **64 KB cartridge ROM** (file `ShootingStars2026.rom`) and uses the **ASCII16** mapper setting.
  Select that setting in your emulator or flash cartridge if it is not detected automatically.
- Controls: **cursor keys and space bar**, or a **joystick** in port 1.
- Sound comes from the built-in sound chip of the MSX; no extra sound cartridge is needed.

## Starting the game

Put the cartridge in the MSX (or load the ROM in your emulator) and switch the computer on.

1. First **FONY presents** appears: the FONY logo scrolls up the screen, then PRESENTS fades in below it.
2. Then comes the **title screen** with a tune. Choose **START** (cursor up/down or joystick up/down, then **fire**) to begin, or **PASSWORD** to continue at a level you reached earlier. The tune keeps playing until you have chosen START or entered a valid password.

![FONY presents](docs/intro.png)

If you leave the title screen alone for about 30 seconds, a **demo** starts: first the **high scores** are shown for 10 seconds, then the story screen for 10 seconds, then the computer plays a random level while the title tune keeps playing (without game sounds). Press fire to stop the demo and start the game.

## The story

Before the first level (after START or after entering a password) the story screen is shown. Press fire to continue.

![The story screen](docs/story.png)

## Controls

| Action | Keyboard | Joystick (port 1) |
|---|---|---|
| Move left | cursor left | stick left |
| Move right | cursor right | stick right |
| Fire (start, continue) | space bar | fire button |

In the title menu, cursor up/down (or joystick up/down) selects START or PASSWORD. Wherever it says "PRESS FIRE", press fire. During the intro, fire skips straight to the title screen.

## Playing

Before each level you see the **mission screen**. It shows the level number, how many stars you have to catch and how many seconds you get.
Below that is a short explanation and two pictures: next to **YES** you see what to catch, next to **NO** what to let fall.
A short bass line plays on this screen. Press fire to start.

![Mission screen](docs/mission.png)

During the game you see at the top:

- **TIME**: the remaining time in seconds. In the last 5 seconds the number turns red and you hear a tick.
- **STARS**: how many stars you have caught out of the number you need (for example 03/10).
- **LIVES**: how many lives you have left. You start with 5, and you get an extra life after levels 5, 10, 15 and 20 (never more than 9).

![Gameplay](docs/gameplay.png)

### What do I catch?

- **Yellow stars** count. Every good star brings you closer to the goal of the level and gives a "ping".
- **Bombs** and **stars of the wrong colour** must be left alone. If you catch one you lose **5 seconds** and hear a buzzer. A bomb sounds extra nasty.
- Listen: a falling star whistles, and the pitch drops the further it falls. With two stars at once you hear two whistles.

If you catch enough stars in time, the level is complete and you move on to the next one.
If time runs out you lose a life and try the same level again. If you lose all your lives it is **game over**: you see a password for the level you were on, and then you return to the title screen.

### Passwords

Every level has its own secret password of **8 capital letters**. When it is **game over**, the game over page shows the password of the level you were playing.
Write it down. Next time, choose **PASSWORD** on the title screen, type the 8 letters on the keyboard (small letters are turned into capitals automatically)
and press **Enter**. Backspace deletes a letter and **Esc** goes back to the title screen. A wrong password is refused; a correct one starts that level with 5 lives.

![Game over with a password (blurred here)](docs/gameover.png)

![Entering a password (blurred here)](docs/password.png)

On levels 19, 20 and 21 the yellow parts of your craft turn **red** while the controls are reversed, and yellow again when they are normal.

### Score and high scores

Every second you have **left** when you complete a level is worth points: **1 point per second in level 1, 2 in level 2, and so on** (level 21: 21 points per second). Each counted second gives a short beep.
After each completed level the **time bonus** screen counts your remaining seconds down while they are added to your score.
A level you lose gives no points. Your score starts at 0 with every new game (also after entering a password).

![The time bonus screen](docs/bonus.png)

When the game is over, or when you complete level 21 and have seen the victory screen, the game checks whether your score is in the **top 5**.
If it is, enter your **initials** (up to 3 letters or digits, **Enter** to confirm, Backspace deletes) and see your name in the list.
The high-score list is also shown in the demo. It lives in the computer's memory only: it is **gone when you switch off or reset the MSX**, and starts again with the five default names.

![The high-score table](docs/highscores.png)

![Entering your initials](docs/entry.png)

### The 21 levels

| Level | What is special? |
|---|---|
| 1 | Stars fall straight down. |
| 2 | The stars start to wave. |
| 3 | Two stars at the same time. |
| 4 | Bombs! Do not catch them. |
| 5 | Zigzagging stars and bombs. |
| 6 | Only **green** stars count. Other colours cost time. |
| 7 | Ice: your craft slides on. Braking takes time, so plan ahead. |
| 8 | The stars turn red and back to yellow. Catch only the yellow ones. |
| 9 | Fast zigzag and bombs. |
| 10 | The stars change colour. Catch them at the moment they are **green**. |
| 11 | Ice, bombs and high speed. |
| 12 | Fast zigzag, bombs and colour changes. |
| 13 | **Spacequake!** The whole screen shakes and the quake also pushes your craft around. |
| 14 | Quake, bombs and zigzag stars. |
| 15 | Quake on the ice. Hold on tight. |
| 16 | The big test: everything at once. |
| 17 | **Left is right!** Same as level 16, but your cursors (and joystick) work the other way around. |
| 18 | **Everything is upside down!** The picture is flipped, your craft is at the top and the stars and bombs rise from below. |
| 19 | Upside down **and** left is right: level 18 with reversed controls. |
| 20 | Almost at the end: upside down, and the controls **flip after every star you catch** (stars that fall past do not count). You start with normal controls. |
| 21 | **The final test:** level 20, but now also on **ice**. |

All mission screens:

![All mission screens](docs/overview-mission-screens.png)

And a look at every level:

![All levels](docs/overview-levels.png)

## You win!

Complete level 21 and you get a special end screen with a spacecraft, a pile of caught stars and a victory tune.
Press fire and your **final score** is shown with four stars dancing around it; press fire again, and if your score is in the top 5 you can enter your initials, then you return to the title screen.

![Win screen](docs/win.png)

![Final score](docs/winscore.png)

## Tips

- Stay in the middle when you do not know where the next star will come from; that way you can go either way.
- Look at the colour of a star before you move under it. In the colour levels it sometimes changes just before you catch it.
- In the ice levels you have to let go in time: your craft keeps sliding for a moment.
- Missing a star is not a problem; catching a bomb is worse. Do not be too greedy.
