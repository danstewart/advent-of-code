package Day08;

use v5.34;
use strict;
use warnings;
use Data::Dumper;
use File::Basename qw/dirname/;
use Cwd            qw/abs_path/;
use File::Slurp;

my $dir      = dirname(__FILE__);
my $dataFile = abs_path("$dir/../data/day08.txt");

sub part01 {
    my $input = read_file($dataFile);
    my ( $seed, $start, $length ) = split /\n/, $input;

    $seed   =~ s/^Seed: //g;
    $start  =~ s/^Password start: //g;
    $length =~ s/^Password length: //g;

    my $c = 1;
    while ( length($seed) < $start + $length ) {
        my $chunk = substr( $seed, $c - 1, $c );

        foreach my $letter ( reverse( split //, $chunk ) ) {
            $seed .= $letter;
        }

        $c++;
    }

    say substr( $seed, $start - 1, $length );
}

1;
