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

    my $totalSquares = 0;
    my @squares      = ();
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

sub part02 {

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

    my $totalSquares = 0;
    my @squares      = ();
    foreach $treePos ( keys %trees ) {
        my ( $topLeftX, $topLeftY ) = split /,/, $treePos;

        # Walk along the x-axis until we find a hit for the right corner
        # then go down the y-axis to try find angled squares
        my $posX = $topLeftX + 1;
        my $posY = $topLeftY;
        while ( $posY <= $maxSquareSize ) {
            while ( $posX <= $maxSquareSize ) {
                if ( exists $trees{"$posX,$posY"} ) {

                    # We have a top right corner, now check for bottom left and bottom right
                    my $topLeft  = $treePos;
                    my $topRight = "$posX,$posY";

                    my $xDiff = $posX - $topLeftX;
                    my $yDiff = $posY - $topLeftY;

                    my @bottomLeft  = ( $topLeftX - $yDiff, $topLeftY + $xDiff );
                    my $bottomLeft  = "$bottomLeft[0],$bottomLeft[1]";
                    my @bottomRight = ( $bottomLeft[0] + $xDiff, $bottomLeft[1] + $yDiff );
                    my $bottomRight = "$bottomRight[0],$bottomRight[1]";

                    if ( exists $trees{$bottomLeft} && exists $trees{$bottomRight} ) {

                        # We found a square
                        $totalSquares++;
                        push @squares, "$topLeft -> $topRight -> $bottomLeft -> $bottomRight";
                    }
                }

                $posX++;
            }

            $posY++;
            $posX = $topLeftX + 1;
        }
    }

    say "Total squares: $totalSquares";
}

1;
