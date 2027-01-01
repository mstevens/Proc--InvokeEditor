use strict;
use warnings;

my ($mode, $file) = @ARGV;
exit 7 if $mode eq 'fail';

open my $in, '<', $file or die "$file: $!";
my $text = do { local $/; <$in> };
close $in or die "$file: $!";

if ($mode eq 'filename') {
    $text = $file;
} elsif ($mode eq 'uppercase') {
    $text = uc $text;
} else {
    die "Unknown editor mode: $mode";
}

open my $out, '>', $file or die "$file: $!";
print $out $text or die "$file: $!";
close $out or die "$file: $!";
