#!/usr/bin/env perl

use strict;
use warnings;
use feature qw/say/;

use File::Basename qw/dirname/;
use Cwd 'abs_path';
use lib dirname( abs_path($0) ) . '/src';

my ( $day, $part ) = @ARGV;
if ( !$day || !$part ) {
    say "Usage: main.pl <day number> <part>";
    exit 1;
}

# Format input with leading zero (1 -> 01)
$day  = sprintf( "%02d", $day );
$part = sprintf( "%02d", $part );

# Import and run right day and part
my $dayModule = "Day$day";
my $partFunc  = "part$part";
require "$dayModule.pm";
$dayModule->$partFunc();
