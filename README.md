# PDL-Games

<img width="602" height="430" alt="glampdl" src="https://github.com/user-attachments/assets/64de1847-4c75-49c4-98ee-6a7ded84d104" />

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

##### `pdl`
This is where the PDL experiments happen. The sprite is really a set of points which are used to create a Polyline.
It is these points that are manipulated.  The points may be translated rotated, transformed, etc.
A sprite is created with a set of parameters, such as:-


```
    $gameEngine->addSprite({points=>[[10,10],[20,20],[10,20],[20,10],[20,20]],
                velocity=>[5,5],
                bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                name=>"test"});
```
Internally the points are converted into a **ndarray** using `pdl`. :- 
```
     $self->{points}   = pdl($params{points}) ;
```

##### `random`     
A random Sprite could also be created: -

```
    $gameEngine->addSprite({random=>{n=>10,size=>20}},
                velocity=>[5,5],
                bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                name=>"test"});
```
Internally a random set of points is created...PDL fortunately has a helpful way of
creating an [ndarray populated with random data](https://github.com/PDLPorters/pdl/wiki/Create-a-piddle-of-any-dimensions-with-every-element-a-random-integer-between-MAX-and-MIN).  `random(<dim1>,[..<dim2> etc})` creates an ndArray populated with random numbers between 0 and 1.  These are NOT truly random, unless seeded with `srandom()` or other clever ways.

```
     $points =(( (random(2 , $n_of_points)) * ( $size + 1 )))->floor;
     # $n_of_points 2d random points of 0 - $size units longs
```

##### `zeroes` and `ones`

Creating a pre-populated ndarray is helpful starting point, and the simplest ways may be to just use `zeroes` and `ones`.  These can be manipulated and filled with other data. `xlinvals` creates a linear series from a starting point to a end point.  The following example generates an ndarray that is populated with $n numbers from 0 - 2*pi (well, less than 2pi) to create a set of angles to make a circle

```
      my $theta = zeroes($n)->xlinvals(0, 2 * PI * (1-1/$n));
      # $n angles distributed around a circle 
```

This sprites are converted into something that GLAM can understand using `unpdl` in the Game Engine.  When perl scalars are required, an ndarray can be converted back into a Perl scalar so other modules can use the data.


```
    $canvas_object->polyline([map {new Vector2($_)}@{unpdl($_->{points})}],2);
```



##### `unpdl`

These sprites are converted into something that GLAM can understand using `unpdl` in the Game Engine.
GLAM uses an internal Vector2 object to represent 2 dimensional vectors. and the canvas uses a polyline
method.  Other may be used in the future...but for the moment we will use just use this drawing method.

```
    $canvas_object->polyline([map {new Vector2($_)}@{unpdl($_->{points})}],2);
```


#### Transformations

Having created the Sprite, the sprite's points are updated with each cycle.  PDL makes this easy by
intuitively overloading the normal operators when dealing with numbers e.g. +,-,* \ etc.
The velocity vector can be modified by a acceleration vector, and then the velocity vector is added
to all the points in the Sprite at each time interval.

```
  $self->{velocity}+=$self->{acceleration};
  $self->{points}+=$self->{velocity};
```
#### Tests

##### `cat` , `xchg`, `minimaximum`

One of the things that a sprite objects needs to be able to do is detect when it touches something or is
at the edge of the screen.  One method maybe to get its *bounding box*...get the coordinates of a box that
contains all the points of the sprite.  Typically one could go through each of the points and collect the
highest and lowest X and Y values.    The following does that for you in 

```
  cat($self->{points}->xchg(0, 1)->minmaximum);
```

Here 
* `xchg` swaps the two dimensions so a set of [x,y] coordinates (the points in the Sprite) becomes a collection of
all the X values and a collection of all the Y values.
* `minimaximum` returns the minimums and maximums of the set of X values and Y values
* `cat` concatenates two ndarrays to restore x-y pairs

This effectively creates the bottom left and top right corners of a bounding rectangle


##### `at`

specific values may be extracted using `at`.  Two bounding boxes from the above method can be used to test if two rectangles (containing the sprites's points) overlap, this testing for one form of *collision*: -


```
  my $bb=$self->boundingBox();
  my $aa=$other->boundingBox();
  if (
    $aa->at(0,0) < $bb->at(0,1) &&
    $aa->at(0,1) > $bb->at(0,0) &&
    $aa->at(1,0) < $bb->at(1,1) &&
    $aa->at(1,1) > $bb->at(1,0)
  ){...}
```

## CHANGES

###### v0.051
* polygons and stars
<img width="598" height="430" alt="glampdl" src="https://github.com/user-attachments/assets/9b1fa082-57f4-40d7-9d9b-0f58056d3309" />




###### v0.052
* center
* spin
* flip
<img width="602" height="430" alt="glampdl" src="https://github.com/user-attachments/assets/28160b53-916f-42ba-a6ce-3b351206dd50" />
