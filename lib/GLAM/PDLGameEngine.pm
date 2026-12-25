package PDLGameEngine;
use strict;use warnings;
our $VERSION='0.052';
use PDL;
sub new{
   my ($class,$w,$sprites)=@_;
   my $self= {w     => $w,
              sprites   => {},
              background=> {},
              widgets   => {},
             };
   bless $self,$class;
   return $self;
}

sub addSprite{
  my ($self,$sprite)=@_;
  $self->{sprites}->{$sprite->{name}}=PDLSprite->new($sprite);
};


sub updateAll{
  my ($self)=@_;
  $self->collision();
  $_->update() foreach (values %{$self->{sprites}})
  
}

sub draw{
  my ($self)=@_;
  foreach (values %{$self->{sprites}}){
    $self->{w}->colour($_->{colour}||"yellow");
    $self->{w}->polyline([map {new Vector2($_)}@{unpdl($_->{points})}],2,1);
  }
}

sub collision{
	my $self=shift;
  my @Sprts=values %{$self->{sprites}};
  foreach my $start (0..$#Sprts-1){
		foreach my $test($start+1..$#Sprts){
			$Sprts[$start]->aabbCollision($Sprts[$test])
		}
	}
}


1;

package PDLSprite;
use PDL;
use PDL::Constants qw(PI);


our @colours=qw/aliceblue	antiquewhite	aqua	aquamarine	azure	beige
	bisque	black	blanchedalmond	blue	blueviolet	brown	burlywood	cadetblue
  chartreuse	chocolate	coral	cornflowerblue	cornsilk	crimson	cyan
  darkblue	darkcyan	darkgoldenrod	darkgray	darkgreen	darkgray
  darkkhaki	darkmagenta	darkolivegreen	darkorange	darkorchid
  darkred	darksalmon	darkseagreen	darkslateblue	darkslategray
  darkslategray	darkturquoise	darkviolet	deeppink	deepskyblue
  dimgray	dimgray	dodgerblue	firebrick	floralwhite	forestgreen	fuchsia
  gainsboro	ghostwhite	gold	goldenrod	gray	green	greenyellow	gray	
  honeydew	hotpink	indianred	indigo	ivory	khaki	lavender	lavenderblush	
  lawngreen	lemonchiffon	lightblue	lightcoral	lightcyan	lightgoldenrodyellow	
  lightgray	lightgreen	lightgray	lightpink	lightsalmon	lightseagreen	lightskyblue	
  lightslategray	lightslategray	lightsteelblue	lightyellow	lime	
  limegreen	linen	magenta	maroon	mediumaquamarine	mediumblue	
  mediumorchid	mediumpurple	mediumseagreen	mediumslateblue	
  mediumspringgreen	mediumturquoise	mediumvioletred	midnightblue	
  mintcream	mistyrose	moccasin	navajowhite	navy	oldlace	olive	olivedrab	
  orange	orangered	orchid	palegoldenrod	palegreen	paleturquoise	
  palevioletred	papayawhip	peachpuff	peru	pink	plum	powderblue	
  purple	red	rosybrown	royalblue	saddlebrown	salmon	sandybrown	
  seagreen	seashell	sienna	silver	skyblue	slateblue	slategray	
  slategray	snow	springgreen	steelblue	tan	teal	thistle	tomato
	turquoise	violet	wheat	white	whitesmoke	yellow	yellowgreen/;
  
sub new{
   my ($class,@params)=@_;
   my %params=ref $params[0]?%{$params[0]}:@params;
   my $self= {position => pdl($params{position}//[[0,0]]),
              velocity => pdl($params{velocity}//[[1,1]]),
              acc      => pdl($params{acc}//[[0,0]]),
              spin     => $params{spin}//0,
              bounds   => $params{bounds}//[[0,0],[100,100]],
              onEdge   => $params{onEdge} // "",
              name     => $params{name}//"",
              colour   => $params{colour}//"",
              touch    => {},
             };
             
   bless $self,$class;
   if (exists $params{points}){
     $self->{points}   = pdl($params{points}) ;
    # print $self->{points};
   }
   elsif(exists $params{random}){
     $self->{points} =(( (random(2 , $params{random}->{n})) * ( $params{random}->{size} + 1 )))->floor;
    # print $self->{points};
   }
   elsif(exists $params{polygon}){
     my $theta = zeroes($params{polygon}->{n})->xlinvals(0, 2 * PI * (1-1/$params{polygon}->{n}));
     print $theta;
     my $x = ( cos($theta) + 1 )*$params{polygon}->{size}/2 ;
     my $y = ( sin($theta) + 1 )*$params{polygon}->{size}/2 ;
     $self->{points} = cat($x, $y)->transpose;
     print $self->{points};
   }
   elsif(exists $params{star}){
     my ($n,$size,$depth)=@{$params{star}}{"n","size","depth"};
     $depth//=.75;
     my $theta = zeroes($params{star}->{n}*2)->xlinvals(0, 2 * PI * (1-1/($params{star}->{n}*2)));
     my $odds =  zeroes($params{star}->{n}*2)->xlinvals(0, $params{star}->{n}*2-1) % 2;
     my $spikes= (ones ($params{star}->{n}*2) - $odds*$depth ) ;
     # print $spikes,"\n";
     my $x =  cos($theta) * $spikes * $params{star}->{size}/2 ;
     my $y =  sin($theta) * $spikes * $params{star}->{size}/2 ;
     $self->{points} = cat($x, $y)->transpose;
     # print $self->{points};
     
   }
   return $self;
}


sub transform{
  my ($self)=@_;
  
}

sub update{
  my ($self)=@_;
  $self->edgeBounce() if $self->{onEdge} eq "bounce";
  $self->edgeReappear() if $self->{onEdge} eq "reappear";
  $self->{points}+=$self->{velocity};
  $self->spin($self->{spin}) if $self->{spin};;
}

sub edgeBounce{
  my ($self)=@_;
  my $edge=$self->edge();
  if ($edge->[0]){
    $self->{velocity}->slice("0")*=-1  ;
    $self->{points}+=$self->{velocity};
    $self->hFlip();
  }
  if ($edge->[1]){
    $self->{velocity}->slice("1")*=-1  ;
    $self->{points}+=$self->{velocity};
    $self->vFlip();
  }
  
}

sub edgeReappear{
  my ($self)=@_;
  my $edge=$self->edge();
  $self->{points}-=pdl([[$self->{bounds}[1][0],0]]) if ($edge->[0]==1) ;
  $self->{points}+=pdl([[$self->{bounds}[1][0],0]]) if ($edge->[0]==-1) ;
  $self->{points}-=pdl([[0,$self->{bounds}[1][1]]]) if ($edge->[1]==1) ;
  $self->{points}+=pdl([[0,$self->{bounds}[1][1]]]) if ($edge->[1]==-1) ;
}

sub edge{
  my ($self)=@_;
  my $bb=$self->boundingBox();
  return [$bb->at(0,0)<$self->{bounds}[0][0]?-1:($bb->at(0,1)>$self->{bounds}[1][0]?1:0),
          $bb->at(1,0)<$self->{bounds}[0][1]?-1:($bb->at(1,1)>$self->{bounds}[1][1]?1:0)]
}

sub boundingBox{
  my ($self)=@_;
  #my ($mins, $maxs) = $self->{points}->xchg(0, 1)->minmaximum;
  return cat(($self->{points}->xchg(0, 1)->minmaximum)[0,1]);
}

sub boundingCircle{
  my ($self)=@_;
}

sub aabbCollision{  # detect bound box collisions within elements in $sprites;
  my ($self,$other)=@_;
  my $bb=$self->boundingBox();
  my $aa=$other->boundingBox();
  if (
    $aa->at(0,0) < $bb->at(0,1) &&
    $aa->at(0,1) > $bb->at(0,0) &&
    $aa->at(1,0) < $bb->at(1,1) &&
    $aa->at(1,1) > $bb->at(1,0)
  ){
    #print $aa,$bb," Collision between $self->{name} and $other->{name}\n";
    $self->{colour}=(@colours)[rand()*@colours];
    $other->{colour}=(@colours)[rand()*@colours];
    $self->{touch}->{$other->{name}}=1;
    $other->{touch}->{$self->{name}}=1;
  }
  else{
    delete $self->{touch}->{$other->{name}};
    delete $other->{touch}->{$self->{name}};
  }
}

sub radiusCollision{
  
}
  

sub touches{
  my ($self,$other)=@_;
  
  
}

sub resize{
  my ($self,$scale)=@_;
  
}

sub position{
  my ($self)=@_;
  
}


sub vFlip{
  my $self=shift;
  my $a= $self->avgPoints();
  $self->{points}-=$a;
  $self->{points}*=[1,-1];
  $self->{points}+=$a;
}


sub hFlip{
  my $self=shift;
  my $a= $self->avgPoints();
  $self->{points}-=$a;
  $self->{points}*=[-1,1];
  $self->{points}+=$a;
}

sub spin{
  my ($self,$theta)=@_;
  my $a= $self->avgPoints();
  $self->{points}-=$a;
  $self->{points} x=[[cos($theta),-sin($theta)],[sin($theta),cos($theta)]];
  $self->{points}+=$a;
  
  
}

sub avgPoints{
  my $self=shift;
  return $self->{points}->xchg(0, 1)->average();
}

sub modePoints{
  my $self=shift;
  return $self->boundingBox()->xchg(0, 1)->average;
}
