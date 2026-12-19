# PDL-Games

<img width="600" height="428" alt="glampdl" src="https://github.com/user-attachments/assets/b35c0214-bd36-4e55-81b7-8bf469d44bfd" />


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

This is where the PDL experiments happen. The sprite is really a set of points which are used to create a Polyline.
It is these points that are manipulated.  The points may be translated rotated, transformed, etc.
A sprite is created with a set of parameters, such as:-

```
    $gameEngine->addSprite({points=>[[10,10],[20,20],[10,20],[20,10],[20,20]],
                velocity=>[5,5],
                bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                name=>"test"});
```
Internally the points are converted into a **pdl** using. :- 
```
     $self->{points}   = pdl($params{points}) ;
```
     
A random Sprite could also be created: -

```
    $gameEngine->addSprite({random=>{n=>10,size=>20}},
                velocity=>[5,5],
                bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                name=>"test"});
```
Internally a random set of points is created...PDL fortunately has a helpful way of
creating an [ndarray populated with random data](https://github.com/PDLPorters/pdl/wiki/Create-a-piddle-of-any-dimensions-with-every-element-a-random-integer-between-MAX-and-MIN)

```
     $self->{points} =(( (random(2 , $params{random}->{n})) * ( $params{random}->{size} + 1 )))->floor;
```

This sprites are converted into something that GLAM can understand using `unpdl` in the Game Engine


```
    $canvas_object->polyline([map {new Vector2($_)}@{unpdl($_->{points})}],2);
```

Having created the Sprite, the sprites points are updated with each cycle.  PDL makes this easy.
All the "points" are added with the vector displacement per time interval (i.e. the velocity)


```
  $self->{points}+=$self->{velocity};
```

This sprites are converted into something that GLAM can understand using `unpdl` in the Game Engine.
GLAM uses an internal Vector2 object to represent 2 dimensional vectors. and the canvas uses a polyline
method.  Other may be used in the future...but for the moment we will use just use this drawing method.


```
    $canvas_object->polyline([map {new Vector2($_)}@{unpdl($_->{points})}],2);
```


#### Transformations

Having created the Sprite, the sprite's points are updated with each cycle.  PDL makes this easy.
All the "points" are added with the vector displacement per time interval (i.e. the velocity)


```
  $self->{points}+=$self->{velocity};
  
```
