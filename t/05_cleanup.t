use strict;
use warnings;
use Test::More tests => 6;
use File::Temp qw(tempdir);

# File::Temp performs cleanup at process exit. Keep even the retained files
# inside a directory that the parent removes after checking them.
local $ENV{TMPDIR} = tempdir(CLEANUP => 1);
my $child = <<'PERL';
use strict;
use Proc::InvokeEditor;
my %options = @ARGV;
my $editor = Proc::InvokeEditor->new(
    editors => ["$^X t/bin/editor.pl filename"], %options,
);
my $file = $editor->edit('text');
die "Missing file before exit" unless -f $file;
print $file;
PERL

for my $mode (qw(default enabled disabled)) {
    my @args = $mode eq 'default' ? () : (cleanup => $mode eq 'enabled' ? 1 : 0);
    open my $pipe, '-|', $^X, '-Ilib', '-e', $child, @args or die $!;
    my $file = <$pipe>;
    ok(close($pipe) && defined($file), "$mode cleanup: child edited a file");
    if ($mode eq 'disabled') {
        ok(-f $file, 'cleanup => 0 retains the file after exit');
    } else {
        ok(!-e $file, "$mode cleanup removes the file on exit");
    }
}
