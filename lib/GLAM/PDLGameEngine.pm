package PDLGameEngine;
  my ($self,$sprite)=@_;
sub transform{
  my ($self)=@_;
  
}

sub update{
  my ($self)=@_;
  $self->edgeBounce() if $self->{onEdge} eq "bounce";
  $self->edgeReappear() if $self->{onEdge} eq "reappear";
  $self->{velocity}->slice("0")*=-1 if ($edge->[0]) ;
  $self->{velocity}->slice("1")*=-1 if ($edge->[1]) ;
  
  $self->{points}+=$self->{velocity};
}

sub edgeBounce{
  my ($self)=@_;
  my $edge=$self->edge();
  $self->{velocity}->slice("0")*=-1 if ($edge->[0]) ;
  $self->{velocity}->slice("1")*=-1 if ($edge->[1]) ;
  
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
  my ($mins, $maxs) = $self->{points}->xchg(0, 1)->minmaximum;
  my ($min_x, $min_y) = $mins->list;
  my ($max_x, $max_y) = $maxs->list;
  return [$min_x<$self->{bounds}[0][0]?-1:($max_x>$self->{bounds}[1][0]?1:0),
          $min_y<$self->{bounds}[0][1]?-1:($max_y>$self->{bounds}[1][1]?1:0)]
}

sub collision{
  
}


sub resize{
  my ($self)=@_;
  
}

sub position{
  my ($self)=@_;
  
}package PDLGameEngine;

our $VERSION='0.05';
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
  $_->update() foreach (values %{$self->{sprites}})
  
}

sub draw{
  my ($self)=@_;
  foreach (values %{$self->{sprites}}){
    $self->{w}->colour($_->{colour}||"yellow");
    $self->{w}->polyline([map {new Vector2($_)}@{unpdl($_->{points})}],2);
  }
}



1;

package PDLSprite;
use PDL;

sub new{
   my ($class,@params)=@_;
   my %params=ref $params[0]?%{$params[0]}:@params;
   my $self= {position => pdl($params{position}//[[0,0]]),
              velocity => pdl($params{velocity}//[[1,1]]),
              acc      => pdl($params{acc}//[[0,0]]),
              spin     => pdl($params{acc}//[[0,0]]),
              bounds   => $params{bounds}//[[0,0],[100,100]],
              onEdge   => $params{onEdge} // "",
              name     => $params{name}//"",
              colour   => $params{colour}//"",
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
   
   return $self;
}


sub transform{
  my ($self)=@_;
  
}

sub center{
  
}

sub update{
  my ($self)=@_;
  $self->edgeBounce() if $self->{onEdge} eq "bounce";
  $self->edgeReappear() if $self->{onEdge} eq "reappear";
  $self->{velocity}->slice("0")*=-1 if ($edge->[0]) ;
  $self->{velocity}->slice("1")*=-1 if ($edge->[1]) ;
  
  $self->{points}+=$self->{velocity};
}

sub edgeBounce{
  my ($self)=@_;
  my $edge=$self->edge();
  $self->{velocity}->slice("0")*=-1 if ($edge->[0]) ;
  $self->{velocity}->slice("1")*=-1 if ($edge->[1]) ;
  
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
  my ($mins, $maxs) = $self->{points}->xchg(0, 1)->minmaximum;
  my ($min_x, $min_y) = $mins->list;
  my ($max_x, $max_y) = $maxs->list;
  return [$min_x<$self->{bounds}[0][0]?-1:($max_x>$self->{bounds}[1][0]?1:0),
          $min_y<$self->{bounds}[0][1]?-1:($max_y>$self->{bounds}[1][1]?1:0)]
}

sub collision{
  
}


sub resize{
  my ($self)=@_;
  
}

sub position{
  my ($self)=@_;
  
}


sub center{
  
  
}



sub center{
  
  
}
