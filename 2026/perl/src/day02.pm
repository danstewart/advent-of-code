package Day02;

use Data::Dumper;
use feature        qw/say/;
use File::Basename qw/dirname/;
use Cwd            qw/abs_path/;
use File::Slurp;

my $dir      = dirname(__FILE__);
my $dataFile = abs_path("$dir/../data/day02.txt");

my @pattern = qw/r o y g b v/;

sub part01 {
    my $counter = 0;
    my $input   = read_file($dataFile);

    foreach $step ( split //, $input ) {
        do {
            $counter++;
            @pattern = (
                $pattern[1], $pattern[2], $pattern[3],
                $pattern[4], $pattern[5], $pattern[0]
            );
        } while ( $step ne $pattern[0] );
    }

    say "Total steps: $counter";
}

sub part02 {
    my %stepCount = ();
    my $input     = read_file($dataFile);
    foreach $step ( split //, $input ) {
        $stepCount{$step}++;
    }

    my $newInput =
        'r' x $stepCount{'r'}
      . 'v' x $stepCount{'v'}
      . 'b' x $stepCount{'b'}
      . 'g' x $stepCount{'g'}
      . 'y' x $stepCount{'y'}
      . 'o' x $stepCount{'o'};

    say Dumper \%stepCount;

    foreach $step ( split //, $newInput ) {
        do {
            $counter++;
            @pattern = (
                $pattern[1], $pattern[2], $pattern[3],
                $pattern[4], $pattern[5], $pattern[0]
            );
        } while ( $step ne $pattern[0] );
    }

    say "Total steps: $counter";
}

1;
