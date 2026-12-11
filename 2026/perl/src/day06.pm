package Day06;

use Data::Dumper;
use feature        qw/say/;
use File::Basename qw/dirname/;
use Cwd            qw/abs_path/;
use POSIX;

my $dir      = dirname(__FILE__);
my $dataFile = abs_path("$dir/../data/day06.txt");

# Find the common element in two lists ignoring a specific value
sub _findNext {
    my ( $left, $right, $ignore ) = @_;

    foreach my $leftItem (@$left) {
        foreach my $rightItem (@$right) {
            return $rightItem if $rightItem == $leftItem && $rightItem != $ignore;
        }
    }

    die "No match found";
}

sub part01 {
    my %wiring = ();

    open my $info, $dataFile or die "Could not open $dataFile: $!";
    while ( my $line = <$info> ) {
        chomp $line;

        my ( $light, $connections ) = split /-/, $line;

        $wires{$light} = [] unless exists $wires{$light};

        foreach my $otherLight ( split /,/, $connections ) {
            push $wiring{$light}->@*, $otherLight;

            $wiring{$otherLight} = [] unless exists $wiring{$otherLight};
            push $wiring{$otherLight}->@*, $light;
        }

    }
    close $info;

    # Find a corner to start from
    my $totalEdges = 0;
    my $corner     = 0;
    foreach my $light ( keys %wiring ) {
        if ( scalar $wiring{$light}->@* == 2 ) {
            $corner = $light;
            last;
        }
    }

    # Find the edge length and steps to the center
    my $squareLength = sqrt( scalar keys %wiring );
    my $center       = ceil( $squareLength / 2 );
    say "Total lights is " . scalar( keys %wiring ) . ", edge length is $squareLength, center is $center steps away";

    # Now walk in diagonally from one of the corners
    my $pointer         = $corner;
    my @prevConnections = ();

    # Continue walking in diagonally until we hit the middle
    my $stepCounter = 1;
    while (1) {
        say "At $pointer";

        my @connections     = $wiring{$pointer}->@*;
        my @nextConnections = ();

        say "   Connections are " . join( ",", @connections );
        say "   Previous connections were " . join( ",", @prevConnections );

        foreach my $connection (@connections) {
            if ( !grep { $connection == $_ } @prevConnections ) {
                push @nextConnections, $connection;
            }
        }

        say "   Neighbours are " . join( ",", @nextConnections );
        my $next = _findNext( $wiring{ $nextConnections[0] }, $wiring{ $nextConnections[1] }, $pointer );
        @prevConnections = @nextConnections;

        $stepCounter++;
        $pointer = $next;

        if ( $stepCounter == $center ) {
            say "Center is $next";
            last;
        }
    }
}

sub part02 {
    my %wiring = ();

    open my $info, $dataFile or die "Could not open $dataFile: $!";
    while ( my $line = <$info> ) {
        chomp $line;

        my ( $light, $connections ) = split /-/, $line;

        $wires{$light} = [] unless exists $wires{$light};

        foreach my $otherLight ( split /,/, $connections ) {
            push $wiring{$light}->@*, $otherLight;

            $wiring{$otherLight} = [] unless exists $wiring{$otherLight};
            push $wiring{$otherLight}->@*, $light;
        }

    }
    close $info;

    # Find the edge length
    my $squareLength = sqrt( scalar keys %wiring );

    # Find a corner to start from
    my $corner = 0;
    foreach my $light ( keys %wiring ) {
        if ( scalar $wiring{$light}->@* == 2 ) {
            $corner = $light;
            last;
        }
    }

    # Walk around the edge of the square
    my $pointer      = $corner;
    my %seen         = ();
    my @layers       = ();
    my @layer        = ();
    my $nextRowStart = 0;

    # Position mapping for our @layers structure
    # Top left it 0,0 and we cound down to the right
    my %layerMap = ();

    while (1) {
        $seen{$pointer} = 1;

        my @connections = $wiring{$pointer}->@*;
        $layerMap{$pointer} = [ scalar @layer, scalar @layers ];

        # Remove any seen nodes from our connections so we don't walk back on ourselves
        my @validConnections = grep { !exists $seen{$_} } @connections;

        # We're at the end
        if ( scalar @validConnections == 0 ) {
            push @layer,  $pointer;
            push @layers, [ map { $_ } @layer ];
            last;
        }

        # Priority for finding next step
        # 1. There is only one valid step, take it
        # 2. There is an edge or corner that connects to a node we have already processed
        # 3. There is an edge or corner
        my $next = scalar @validConnections == 1 ? $validConnections[0] : 0;
        if ( !$next ) {
            foreach my $connection (@validConnections) {
                my @peekedConnections      = $wiring{$connection}->@*;
                my @validPeekedConnections = grep { !exists $seen{$_} } @peekedConnections;

                # If the next node is an edge or corner AND it's connected to one we've already seen
                if ( scalar( grep { $seen{$_} } @peekedConnections ) == 2 ) {
                    $next = $connection;
                    last;
                }

                if ( scalar @validPeekedConnections <= 2 ) {
                    $next = $connection;
                    next;
                }
            }
        }

        # If this is a new row then flag the unchosen connection to be the start of the next row
        if ( scalar @layer == 0 ) {
            $nextRowStart = ( grep { $_ != $next } @validConnections )[0];
        }

        push @layer, $pointer;

        # Check if we have completed a row, if so then
        # save this row, start a new row, move the pointer to the first in the next row
        if ( scalar @layer == $squareLength ) {
            $pointer = $nextRowStart;
            push @layers, [ map { $_ } @layer ];
            @layer = ();
            next;
        }

        $pointer = $next;
        next;
    }

    # We now have $squareLength layers of $squareLength items in @layers
    my $posOne    = $layerMap{1};
    my $posTwo    = $layerMap{2};
    my $posThree  = $layerMap{3};
    my $posTarget = $layerMap{2026};

    my %coords = (
        1 => [ 47, 30 ],
        2 => [ 29, 59 ],
        3 => [ 56, 35 ],
    );

    # Bit clunky but instead of reorienting the grid we can just check all possible steps from 1, 2 and 3
    # then find which answer is common between all 3 (I hope...)
    my $xStepsOne   = $posTarget->[0] - $posOne->[0];
    my $yStepsOne   = $posTarget->[1] - $posOne->[1];
    my $xStepsTwo   = $posTarget->[0] - $posTwo->[0];
    my $yStepsTwo   = $posTarget->[1] - $posTwo->[1];
    my $xStepsThree = $posTarget->[0] - $posThree->[0];
    my $yStepsThree = $posTarget->[1] - $posThree->[1];

    my %checks = (
        1 => [
            [ $xStepsOne,      $yStepsOne ],
            [ $xStepsOne * -1, $yStepsOne ],
            [ $xStepsOne,      $yStepsOne * -1 ],
            [ $xStepsOne * -1, $yStepsOne * -1 ],
            [ $yStepsOne,      $xStepsOne ],
            [ $yStepsOne * -1, $xStepsOne ],
            [ $yStepsOne,      $xStepsOne * -1 ],
            [ $yStepsOne * -1, $xStepsOne * -1 ]
        ],
        2 => [
            [ $xStepsTwo,      $yStepsTwo ],
            [ $xStepsTwo * -1, $yStepsTwo ],
            [ $xStepsTwo,      $yStepsTwo * -1 ],
            [ $xStepsTwo * -1, $yStepsTwo * -1 ],
            [ $yStepsTwo,      $xStepsTwo ],
            [ $yStepsTwo * -1, $xStepsTwo ],
            [ $yStepsTwo,      $xStepsTwo * -1 ],
            [ $yStepsTwo * -1, $xStepsTwo * -1 ]

        ],
        3 => [
            [ $xStepsThree,      $yStepsThree ],
            [ $xStepsThree * -1, $yStepsThree ],
            [ $xStepsThree,      $yStepsThree * -1 ],
            [ $xStepsThree * -1, $yStepsThree * -1 ],
            [ $yStepsThree,      $xStepsThree ],
            [ $yStepsThree * -1, $xStepsThree ],
            [ $yStepsThree,      $xStepsThree * -1 ],
            [ $yStepsThree * -1, $xStepsThree * -1 ]
        ],
    );

    my %answers = ();
    foreach my $startPoint ( keys %checks ) {
        foreach my $steps ( $checks{$startPoint}->@* ) {
            my $pos = $coords{$startPoint};
            my $x   = $pos->[0] + $steps->[0];
            my $y   = $pos->[1] + $steps->[1];
            $answers{"$x,$y"}++;
        }
    }

    my @keys = sort { $answers{$b} <=> $answers{$a} } keys(%answers);
    say $keys[0];
}

1;
