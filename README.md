# PDL-Games

## Learning PDL Through Gaming (Using GLAM)

PDL manipulates complex numerical data.  Games need complex data manipulations.
I know nothing of PDL, and have a an ultra simple understanding of Game Coding.
This is an opportunity to share a journey through learning both.  It requires [GLAM](https://github.com/saiftynet/GLAM)
to allow the addition of a graphics layer to the games.

#### The Test Application
The test  application is a simple GLAM application [PDL_Game.pl](https://github.com/saiftynet/PDL-Games/blob/main/PDLGames/PDL-Game.pl)
which uses a [Game Engine](https://github.com/saiftynet/PDL-Games/blob/main/lib/GLAM/PDLGameEngine.pm).
The Sprite Objects come with the GameEngine are presently merely a polylines, which can be transformed and rendered.
This is where the PDL magic happens.

#### The Game Engine (PDLGameEngine)

A simple
* the Object Stores sprites, background, widgets etc.
* has method to `addSprite($sprite)` to the sprite bank
* `updateAll()`...instructs sprites to `update()`
* renders sprites ... `draw()`

#### The Sprites (PDLSprite)

This is where the PDL experiments happen
The sprite is really a set of points which are used to create a Polyline.
It is these points that are manipulated.  The points may be translated rotated, transformed, etc.

