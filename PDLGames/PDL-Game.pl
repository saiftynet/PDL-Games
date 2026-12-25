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

my $gl =new GLAM({height=>$WINDOW_HEIGHT,width=>$WINDOW_WIDTH,dt=>$DELTA_TIME_SEC,title=>"PDL Experiments"});
my $idea =new Game($gl->{canvas});
$idea->{engine}->addSprite({ points=>[[10,10],[20,20],[10,20],[20,10],[20,20]],
                             velocity=>[5,6],
                             bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                             onEdge=>"bounce",
                             name=>"test"});
$idea->{engine}->addSprite({ polygon=>{n=>5,size=>50},,
                             velocity=>[2,5],
                             bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                             onEdge=>"reappear",
                             colour=>"red",
                             name=>"test2"}); 
$idea->{engine}->addSprite({ star=>{n=>5,size=>20},,
                             velocity=>[-2,1],
                             bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                             onEdge=>"reappear",
                             colour=>"purple",
                             name=>"test3"});    
$idea->{engine}->addSprite({ star=>{n=>10,size=>10},,
                             velocity=>[1,-4],
                             bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                             onEdge=>"reappear",
                             colour=>"purple",
                             name=>"test4"}); 
$idea->{engine}->addSprite({ points=>[[250,100],[250,200],[150,200],[300,300],[450,200],[350,200],[350,100]],
                             velocity=>[0,0],
                             spin=>0.01,
                             bounds=>[[0,0],[$WINDOW_WIDTH,$WINDOW_HEIGHT]],
                             onEdge=>"bounce",
                             name=>"center"});                                                      
$gl->mainLoop(\&loop);

sub loop{
	my ($app)=@_;
	if($app->key("esc") || $app->key("q")){
		print("goodbye!\n");
		exit(0);
	}
	$idea->update($app->{dt},$app->mousePosition(),$app->button("left"));
}


package Game;
use GLAM::PDLGameEngine;

sub new{
  my ($class, $gl)=@_;
  my $self={w=>$gl,
            engine=>new PDLGameEngine($gl)};
  bless $self, $class;
  return $self;
  
}

sub update{
  my $self=shift;
  $self->{engine}->updateAll();
  $self->{engine}->draw();
}


