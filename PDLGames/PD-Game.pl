use strict;
use warnings;
use lib "../lib/";
use Time::HiRes qw(usleep);
use GLAM::OpenGL;   # Change this line to use GLAM::SDL to use SDL3

# configuration
my $WINDOW_WIDTH=600;
my $WINDOW_HEIGHT=400;
my $FPS=60.0;
my $DELTA_TIME_SEC=1.0/$FPS;

my $gl =new GLAM({height=>$WINDOW_HEIGHT,width=>$WINDOW_WIDTH,dt=>$DELTA_TIME_SEC});
my $idea =new PDLGame($gl->{canvas});
$idea->{sprites}->addSprite({points=>[[10,10],[20,20],[10,20]],
                             velocity=>[5,5],
                             bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                             name=>"test"});
$gl->mainLoop(\&loop);

sub loop{
	my ($app)=@_;
	if($app->key("esc") || $app->key("q")){
		print("goodbye!\n");
		exit(0);
	}
	$idea->update($app->{dt},$app->mousePosition(),$app->button("left"));
}


package PDLGame;
use GLAM::PDLSprites;

sub new{
  my ($class, $gl)=@_;
  my $self={w=>$gl,
            sprites=>new PDLSprites($gl)};
  bless $self, $class;
  return $self;
  
}

sub update{
  my $self=shift;
  $self->{sprites}->updateAll();
  $self->{sprites}->draw();
  
}


