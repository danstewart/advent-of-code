package Day09;

use v5.34;
use strict;
use warnings;
use Data::Dumper;
use File::Basename qw/dirname/;
use Cwd            qw/abs_path/;

my $dir      = dirname(__FILE__);
my $dataFile = abs_path("$dir/../data/day09.txt");

my %printTime = (
    "|" => 2,
    "-" => 3,
    F   => 5,
    7   => 7,
    L   => 11,
    J   => 13,
);

my $rowMult = 1;       # Plus 1 per row from top
my $colMult = 1000;    # Plus 1000 per column from left

sub _tryToFix {
    my ( $x, $y, $board, $maxX, $maxY ) = @_;

    say "Checking $x,$y";

    my @board = $board->@*;

    my @row     = $board[$y]->@*;
    my @prevRow = $y > 0           ? $board[ $y - 1 ]->@* : ();
    my @nextRow = $board[ $y + 1 ] ? $board[ $y + 1 ]->@* : ();

    my $trace = $board->[$y]->[$x];

    # Trace already known, skip
    if ( $trace eq "#" or $trace ne "." or !$trace ) {
        return;
    }

    my $above = @prevRow ? $prevRow[$x]   : undef;
    my $left  = $x > 0   ? $row[ $x - 1 ] : undef;
    my $right = $row[ $x + 1 ];
    my $below = @nextRow ? $nextRow[$x] : undef;

    # say "Connections are above=$above,right=$right,below=$below,left=$left";

    my %validOptions = ( "|" => 1, "-" => 1, "F" => 1, "7" => 1, "L" => 1, "J" => 1 );

    # Cannot connect up
    if ( !$above or $above eq "#" or ( $above ne "|" and $above ne "F" and $above ne "7" and $above ne "." ) ) {
        $validOptions{"|"} = 0;
        $validOptions{"L"} = 0;
        $validOptions{"J"} = 0;
    }

    # MUST connect up
    if ( $above and ( $above eq "|" or $above eq "F" or $above eq "7" ) ) {
        $validOptions{"-"} = 0;
        $validOptions{"F"} = 0;
        $validOptions{"7"} = 0;
    }

    # Cannot connect down
    if ( !$below or $below eq "#" or ( $below ne "|" and $below ne "L" and $below ne "J" and $below ne "." ) ) {
        $validOptions{"|"} = 0;
        $validOptions{"7"} = 0;
        $validOptions{"F"} = 0;
    }

    # MUST connect down
    if ( $below and ( $below eq "|" or $below eq "J" or $below eq "L" ) ) {
        $validOptions{"-"} = 0;
        $validOptions{"J"} = 0;
        $validOptions{"L"} = 0;
    }

    # Cannot connect right
    if ( !$right or $right eq "#" or ( $right ne "-" and $right ne "J" and $right ne "7" and $right ne "." ) ) {
        $validOptions{"-"} = 0;
        $validOptions{"L"} = 0;
        $validOptions{"F"} = 0;
    }

    # MUST connect right
    if ( $right and ( $right eq "-" or $right eq "J" or $right eq "7" ) ) {
        $validOptions{"|"} = 0;
        $validOptions{"J"} = 0;
        $validOptions{"7"} = 0;
    }

    # Cannot connect left
    if ( !$left or $left eq "#" or ( $left ne "-" and $left ne "L" and $left ne "F" and $left ne "." ) ) {
        $validOptions{"-"} = 0;
        $validOptions{"J"} = 0;
        $validOptions{"7"} = 0;
    }

    # MUST connect left
    if ( $left and ( $left eq "-" or $left eq "L" or $left eq "F" ) ) {
        $validOptions{"|"} = 0;
        $validOptions{"L"} = 0;
        $validOptions{"F"} = 0;
    }

    my @validOptions = grep { $validOptions{$_} } keys %validOptions;
    if ( scalar @validOptions == 1 ) {
        say "Changing $x,$y to $validOptions[0]";
        $board->[$y]->[$x] = $validOptions[0];

        # Recheck up
        _tryToFix( $x, $y - 1, $board, $maxX, $maxY ) if $y > 0;

        # Recheck left
        _tryToFix( $x - 1, $y, $board, $maxX, $maxY ) if $x > 0;

        # Recheck right
        _tryToFix( $x + 1, $y, $board, $maxX, $maxY ) if $x + 1 < $maxX;

        # Recheck down
        _tryToFix( $x, $y + 1, $board, $maxX, $maxY ) if $y + 1 < $maxY;
    }
}

sub part01 {
    my @board = ();

    open my $info, $dataFile or die "Could not open $dataFile: $!";
    while ( my $line = <$info> ) {
        chomp $line;
        my @row = split //, $line;
        push @board, \@row;
    }

    my $totalRows = scalar @board;
    for ( my $x = 0 ; $x < $totalRows ; $x++ ) {
        my $totalCols = scalar $board[$x]->@*;
        for ( my $y = 0 ; $y < $totalCols ; $y++ ) {
            _tryToFix( $x, $y, \@board, $totalRows, $totalCols );
        }
    }

    # Calculate print time
    my $printTime = 0;
    for ( my $x = 0 ; $x < $totalRows ; $x++ ) {
        my $totalCols = scalar $board[$x]->@*;
        for ( my $y = 0 ; $y < $totalCols ; $y++ ) {
            my $mult  = 1;
            my $xMult = $x * $colMult;
            my $yMult = $y * $rowMult;

            my $pieceTime = $printTime{ $board[$y]->[$x] };
            next unless $pieceTime;

            say "$x, $y has a base time of $pieceTime and has mult of $xMult and $yMult";

            $printTime += ( $pieceTime * ( $mult + $xMult + $yMult ) );
        }
    }

    for my $row (@board) {
        say join( "", @$row );
    }

    say "Total time is $printTime";
}

1;
