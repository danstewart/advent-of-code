package Day05;

use Data::Dumper;
use feature        qw/say/;
use File::Basename qw/dirname/;
use Cwd            qw/abs_path/;
use File::Slurp;
use POSIX;
use List::Util qw/sum/;

my $dir      = dirname(__FILE__);
my $dataFile = abs_path("$dir/../data/day05.txt");

sub _append {
    my ( $curr, $pushed ) = @_;
    return $pushed if ( $curr == 0 );
    return $curr . $pushed;
}

sub _mult {
    my ( $curr, $pushed ) = @_;
    return $curr * $pushed;
}

sub _div {
    my ( $curr, $pushed ) = @_;
    return floor( $curr / $pushed );
}

sub _oct {
    my ($curr) = @_;
    return sprintf( "%o", $curr );
}

sub _swap {
    my ( $curr, $from, $to ) = @_;
    $curr =~ s/$from/$to/g;
    return $curr;
}

sub _bksp {
    my ($curr) = @_;
    my @parts  = split //, $curr;
    pop @parts;
    return 0 if !@parts;
    return join '', @parts;
}

sub _parseButton {
    my ($button) = @_;

    # Plain button (eg. [7])
    if ( $button =~ /\[(\d)\]/ ) {
        return [ "append", $1 ];
    }

    # Multiply (eg. [*7])
    if ( $button =~ /\[\*(\d)\]/ ) {
        return [ "mult", $1 ];
    }

    # Divide (eg. [/7])
    if ( $button =~ /\[\/(\d)\]/ ) {
        return [ "div", $1 ];
    }

    # Swap (eg. [7->9])
    if ( $button =~ /\[(\d)\-\>(\d)\]/ ) {
        return [ "swap", $1, $2 ];
    }

    # Octal (eg. [oct])
    if ( $button eq '[oct]' ) {
        return ["oct"];
    }

    # Backspace (eg. [bksp])
    if ( $button eq '[bksp]' ) {
        return ["bksp"];
    }

    die "$button is unknown";
}

sub _press {
    my ( $curr, $button ) = @_;

    my ( $op, @args ) = @{ _parseButton($button) };

    return "_$op"->( $curr, @args );
}

sub part01 {
    my $input = read_file($dataFile);
    chomp $input;

    my @buttons = split / /, $input;

    my %combos = ();
    foreach my $b1 (@buttons) {
        foreach my $b2 (@buttons) {
            foreach my $b3 (@buttons) {
                $combos{$b1}++;
                $combos{ join ':', ( $b1, $b2 ) }++;
                $combos{ join ':', ( $b1, $b2, $b3 ) }++;
            }
        }
    }

    my $total = 0;
    my %seen  = ();
    foreach my $combo ( keys %combos ) {
        my ( $op1, $op2, $op3 ) = split /:/, $combo;

        my $curr = _press( 0, $op1 );
        $curr = _press( $curr, $op2 ) if $op2;
        $curr = _press( $curr, $op3 ) if $op3;

        $total += $curr if !$seen{$curr}++;
    }

    say "Result: $total";
}

sub part02 {
    my $input = read_file($dataFile);
    chomp $input;

    my @buttons = split / /, $input;

    # Mapping of "$numberBefore:$op" so we don't do duplicates
    # eg. If we have done 123*9 once, we don't need to follow that chain again
    my %seenOps = ();
    my %answers = ();

    sub pressAllTheThings {
        my ( $curr, $op, $buttons, $seen, $answers ) = @_;
        my $key = "$curr:$op";

        # We've already been down this route, bail out
        if ( exists $seen->{$key} ) {

            # say "Already seen $key";
            return -1;
        }

        my $answer = _press( $curr, $op );

        # If our answer exceeds 4 digits then rollback to previous results
        if ( length $answer > 4 ) {
            $answer = $curr;
        }
        $seen->{$key}       = $answer;
        $answers->{$answer} = 1;

        foreach my $button (@$buttons) {
            my $result = pressAllTheThings( $answer, $button, $buttons, $seen, $answers );

            # Hit invalid result, stop processing this chain
            last if ( $result == -1 );
        }
    }

    foreach my $button (@buttons) {
        pressAllTheThings( 0, $button, \@buttons, \%seenOps, \%answers );
    }

    my $total = sum keys %answers;
    say "Result: $total";
}

1;
