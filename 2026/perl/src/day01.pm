package Day01;

use Data::Dumper;
use feature        qw/say/;
use File::Basename qw/dirname/;
use Cwd            qw/abs_path/;

my $dir      = dirname(__FILE__);
my $dataFile = abs_path("$dir/../data/day01.txt");

sub part01 {
    my %counter = ();

    # Process file
    open my $info, $dataFile or die "Could not open $dataFile: $!";
    while ( my $line = <$info> ) {
        chomp $line;
        if ( !exists $counter{$line} ) {
            $counter{$line} = 0;
        }
        $counter{$line}++;
    }
    close $info;

    # Find most common 3
    my @keys = sort { $counter{$b} <=> $counter{$a} } keys(%counter);

    # Mafs
    my $result = $keys[0] * $keys[1] * $keys[2];

    say "$keys[0] * $keys[1] * $keys[2] = $result";
}

sub part02 {
    my %counter = ();

    # Process file
    open my $info, $dataFile or die "Could not open $dataFile: $!";
    while ( my $line = <$info> ) {
        chomp $line;
        if ( !exists $counter{$line} ) {
            $counter{$line} = 0;
        }
        $counter{$line}++;
    }
    close $info;

    # Find least common 3
    my @keys = sort { $counter{$a} <=> $counter{$b} } keys(%counter);

    # Mafs
    my $result = $keys[0] * $keys[1] * $keys[2];

    say "$keys[0] * $keys[1] * $keys[2] = $result";
}

1;
