package Day04;

use Data::Dumper;
use feature        qw/say/;
use File::Basename qw/dirname/;
use Cwd            qw/abs_path/;
use File::Slurp;

my $dir      = dirname(__FILE__);
my $dataFile = abs_path("$dir/../data/day04.txt");

sub uniq {
    my %seen;
    grep !$seen{$_}++, @_;
}

sub part01 {
    my $totalOps = 0;

    open my $info, $dataFile or die "Could not open $dataFile: $!";
    while ( my $line = <$info> ) {
        chomp $line;

        my @barcode = ();
        my %counter = ();
        foreach my $char ( split //, $line ) {
            push @barcode, $char;
            $counter{$char}++;
        }

        # If all blanks or all a single known colour
        if ( scalar keys %counter == 1 ) {
            $totalOps++;
            next;
        }

        # If only one known colour then it's one op
        if ( scalar keys %counter == 2 && $counter{"?"} > 0 ) {
            $totalOps++;
            next;
        }

        # Find the shortest repeating substring in our barcode
        # The shortest substring length is the total unique colours
        my @uniqueColors = uniq( grep { $_ ne "?" } @barcode );
        my $subStringLen = scalar @uniqueColors;
        while ( $subStringLen <= scalar @barcode ) {
            my $subString = join "", @barcode[ 0 .. $subStringLen - 1 ];

            # Repeat our chunk until it's as long as the barcode we're comparing to
            my @subStringChars = split //, $subString;
            my $subStringMatch = 1;
            my $subStringIdx   = 0;
            for ( my $idx = 0 ; $idx < scalar @barcode ; $idx++ ) {

                # Reset our substring pointer once we reach the end
                if ( $subStringIdx > $#subStringChars ) {
                    $subStringIdx = 0;
                }

                # '?' in the original barcode always matches
                if ( $barcode[$idx] eq "?" ) {
                    $subStringIdx++;
                    next;
                }

                # We can change '?' in our substring but only one time
                if ( $subStringChars[$subStringIdx] eq "?" ) {
                    $subStringChars[$subStringIdx] = $barcode[$idx];
                }

                if ( $subStringChars[$subStringIdx] ne $barcode[$idx] ) {

                    # Failed
                    $subStringMatch = 0;
                    last;
                }

                $subStringIdx++;
            }

            if ($subStringMatch) {
                $totalOps += $subStringLen;
                last;
            }

            $subStringLen++;
        }
    }
    close $info;

    say "Total operations: $totalOps";
}

sub part02 {
    my $totalOps = 0;

    my $input = read_file($dataFile);
    $input =~ s/\n//g;

    my @barcode = ();
    my %counter = ();
    foreach my $char ( split //, $input ) {
        push @barcode, $char;
        $counter{$char}++;
    }

    # If all blanks or all a single known colour
    if ( scalar keys %counter == 1 ) {
        $totalOps++;
        next;
    }

    # If only one known colour then it's one op
    if ( scalar keys %counter == 2 && $counter{"?"} > 0 ) {
        $totalOps++;
        next;
    }

    # Find the shortest repeating substring in our barcode
    # The shortest substring length is the total unique colours
    my @uniqueColors = uniq( grep { $_ ne "?" } @barcode );
    my $subStringLen = scalar @uniqueColors;
    while ( $subStringLen <= scalar @barcode ) {
        my $subString = join "", @barcode[ 0 .. $subStringLen - 1 ];

        # Repeat our chunk until it's as long as the barcode we're comparing to
        my @subStringChars = split //, $subString;
        my $subStringMatch = 1;
        my $subStringIdx   = 0;
        for ( my $idx = 0 ; $idx < scalar @barcode ; $idx++ ) {

            # Reset our substring pointer once we reach the end
            if ( $subStringIdx > $#subStringChars ) {
                $subStringIdx = 0;
            }

            # '?' in the original barcode always matches
            if ( $barcode[$idx] eq "?" ) {
                $subStringIdx++;
                next;
            }

            # We can change '?' in our substring but only one time
            if ( $subStringChars[$subStringIdx] eq "?" ) {
                $subStringChars[$subStringIdx] = $barcode[$idx];
            }

            if ( $subStringChars[$subStringIdx] ne $barcode[$idx] ) {

                # Failed
                $subStringMatch = 0;
                last;
            }

            $subStringIdx++;
        }

        if ($subStringMatch) {
            $totalOps += $subStringLen;
            last;
        }

        $subStringLen++;
    }

    say "Total operations: $totalOps";
}

1;
