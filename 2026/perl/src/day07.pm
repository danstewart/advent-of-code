package Day07;

use v5.34;
use strict;
use warnings;
use Data::Dumper;
use File::Basename qw/dirname/;
use Cwd            qw/abs_path/;

my $dir      = dirname(__FILE__);
my $dataFile = abs_path("$dir/../data/day07.txt");

sub part01 {
    my %dependencyMap = ();
    my %logicMap      = ();
    my %coords        = ();

    open my $info, $dataFile or die "Could not open $dataFile: $!";
    while ( my $line = <$info> ) {
        chomp $line;

        if ( $line =~ m/(\w+) is at (\d+),(\d+)/ ) {
            my ( $key, $x, $y ) = ( $1, $2, $3 );

            $coords{$key} = [ $x, $y ];
            next;
        }

        if ( $line =~ m/(\w+) is ([+\-])(\d+),([+\-])(\d+) from (\w+)/ ) {
            my ( $key, $opX, $numX, $opY, $numY, $relativeTo ) = ( $1, $2, $3, $4, $5, $6 );

            push $dependencyMap{$key}->@*, $relativeTo;
            $logicMap{$key} = [ "relative", $opX, $numX, $opY, $numY, $relativeTo ];
            next;
        }

        if ( $line =~ m/(\w+) is between (\w+) and (\w+)/ ) {
            my ( $key, $left, $right ) = ( $1, $2, $3 );

            push $dependencyMap{$key}->@*, $left;
            push $dependencyMap{$key}->@*, $right;
            $logicMap{$key} = [ "between", $left, $right ];
            next;
        }
    }
    close $info;

    my sub between {
        my ( $left, $right ) = @_;
        my $posLeft  = $coords{$left};
        my $posRight = $coords{$right};

        my $x = ( $posLeft->[0] + $posRight->[0] ) / 2;
        my $y = ( $posLeft->[1] + $posRight->[1] ) / 2;

        return [ $x, $y ];
    }

    my sub relative {
        my ( $opX, $numX, $opY, $numY, $relativeTo ) = @_;
        my $pos = $coords{$relativeTo};

        my $x = $opX eq "+" ? $pos->[0] + $numX : $pos->[0] - $numX;
        my $y = $opY eq "+" ? $pos->[1] + $numY : $pos->[1] - $numY;

        return [ $x, $y ];
    }

    my sub resolve {
        my ($key) = @_;

        # Already mapped, nothing to do
        if ( exists $coords{$key} ) {
            return;
        }

        # Ensure all dependencies are mapped
        if ( exists $dependencyMap{$key} ) {
            foreach my $dep ( $dependencyMap{$key}->@* ) {
                __SUB__->($dep);
            }
        }

        # All deps are available, now do the logicMap
        my ( $op, @args ) = $logicMap{$key}->@*;

        if ( $op eq "between" ) {
            $coords{$key} = between(@args);
        }
        if ( $op eq "relative" ) {
            $coords{$key} = relative(@args);
        }
    }

    resolve("SHOVEL");
    say "The shovel can be found at " . join( ",", $coords{"SHOVEL"}->@* );
}

1;
