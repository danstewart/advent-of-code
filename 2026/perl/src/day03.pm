package Day03;

use Data::Dumper;
use feature        qw/say/;
use File::Basename qw/dirname/;
use Cwd            qw/abs_path/;

my $dir      = dirname(__FILE__);
my $dataFile = abs_path("$dir/../data/day03.txt");

sub part01 {

    # Find all the trees
    my %trees = ();

    my $yAxis = 1;
    open my $info, $dataFile or die "Could not open $dataFile: $!";
    while ( my $line = <$info> ) {
        chomp $line;

        my $xAxis = 1;
        foreach $tree ( split //, $line ) {
            if ( $tree eq "#" ) {
                $trees{"$xAxis,$yAxis"} = 1;
            }
            $xAxis++;
        }
        $yAxis++;
    }
    close $info;

    # Input is 141x141
    my $maxSquareSize = $yAxis - 1;

    my $totalSquare = 0;
    my @squares     = ();
    foreach $treePos ( keys %trees ) {
        my ( $topLeftX, $topLeftY ) = split /,/, $treePos;

        # Walk along the x-axis until we find a hit for the right corner
        my $posX = $topLeftX + 1;
        my $posY = $topLeftY;
        while ( $posX <= $maxSquareSize ) {
            if ( exists $trees{"$posX,$posY"} ) {

                # We have a top right corner, now check for bottom left and bottom right
                my $topLeft    = $treePos;
                my $topRight   = "$posX,$posY";
                my $squareSize = $posX - $topLeftX;
                my $bottomRow  = $posY + $squareSize;

                my $bottomLeft  = "$topLeftX,$bottomRow";
                my $bottomRight = "$posX,$bottomRow";

                if ( exists $trees{$bottomLeft} && exists $trees{$bottomRight} ) {

                    # We found a square
                    $totalSquares++;
                    push @squares, "$topLeft -> $topRight -> $bottomLeft -> $bottomRight";
                }
            }

            $posX++;
        }
    }

    say "Total squares: $totalSquares";
}

1;
