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

1;
