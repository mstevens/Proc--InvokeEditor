#!/usr/local/bin/perl -w

use strict;
use File::Basename qw(basename dirname);
use Proc::InvokeEditor;
use Test::More tests => 18;

# create a new object?
my $e = new Proc::InvokeEditor;
ok(defined($e), 'Object created');
is(ref($e), 'Proc::InvokeEditor', 'Object type correct');

# set and get editors
$e->editors(['vi', 'emacs', 'ed']);
my $editors = $e->editors;
ok(eq_array($editors, ['vi', 'emacs', 'ed']), 'can set editors');

# constructor defaults and explicit false values
is($e->cleanup, 1, 'Cleanup defaults to enabled');
is(Proc::InvokeEditor->new(cleanup => 0)->cleanup, 0,
   'Constructor accepts cleanup => 0');
is(Proc::InvokeEditor->new(cleanup => undef)->cleanup, 1,
   'Undefined cleanup preserves the default');

# set and get cleanup
$e->cleanup(0);
my $cleanup = $e->cleanup;
is($cleanup, 0, 'Cleanup can be disabled after construction');

# prepend something to editors, see if it works
$e->editors_prepend(['vim']);
$editors = $e->editors;
ok(eq_array($editors, ['vim', 'vi', 'emacs', 'ed']), 'can prepend');

# can prepend env
$ENV{FOO} = 'x';
$ENV{BAR} = 'y';
$e->editors_env(['FOO', 'BAR']);
$editors = $e->editors;
ok(eq_array($editors, ['x', 'y', 'vim', 'vi', 'emacs', 'ed']), 'can env prepend');

# can we find any first usable editor?
my $f = Proc::InvokeEditor->first_usable;
ok(defined $f, 'first usable editor was defined');
is(ref($f), 'ARRAY', 'usable editor was an array');

eval { Proc::InvokeEditor->new('cleanup') };
like($@, qr/even number of parameters/, 'reject an incomplete constructor option');

eval { Proc::InvokeEditor->new(editors => 'vi')->edit('text') };
like($@, qr/array reference of editors/, 'reject a malformed editor list on edit');

{
    local $ENV{INVOKE_EDITOR_MISSING};
    delete $ENV{INVOKE_EDITOR_MISSING};
    my @before = @{$e->editors};
    is_deeply($e->editors_env(['INVOKE_EDITOR_MISSING']), \@before,
              'ignore missing environment variables');
    is_deeply($e->editors_env([]), \@before, 'empty environment list is a no-op');
}

{
    local $ENV{PATH} = dirname($^X);
    $e->editors([undef, '', 'no-such-editor']);
    eval { $e->first_usable };
    like($@, qr/Couldn't find an editor/, 'report when no editor can be found');
    $e->editors([@{$e->editors}, basename($^X) . ' -w']);
    is_deeply($e->first_usable, [$^X, '-w'], 'search PATH and preserve arguments');
}

{
    # Exercise Windows argument parsing using a real executable on this host.
    local $^O = 'MSWin32';
    $e->editors([qq{"$^X" "C:\\Program Files\\config.ini"}]);
    is_deeply($e->first_usable, [$^X, 'C:\Program Files\config.ini'],
              'Windows parsing preserves quoted arguments and backslashes');
}
