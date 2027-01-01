use strict;
use warnings;
use Test::More tests => 12;
use Proc::InvokeEditor;

my $helper = "$^X t/bin/editor.pl";
local @Proc::InvokeEditor::DEFAULT_EDITORS = ("$helper uppercase");
my $editor = Proc::InvokeEditor->new;

is(scalar Proc::InvokeEditor->edit("abc\n"), "ABC\n",
   'class method returns modified text');
is(scalar $editor->edit(['one', 'two']), "ONE\nTWO",
   'array input is joined before editing');
my @lines = $editor->edit("one\ntwo\n");
is_deeply(\@lines, ['ONE', 'TWO'], 'list context returns edited lines');
is(scalar $editor->edit(''), '', 'empty document round-trips');

$editor->editors(["$helper filename"]);
my $first = $editor->edit('text', '.xml');
like($first, qr/\.xml\z/, 'editor receives a filename with the requested suffix');
isnt(scalar $editor->edit('text'), $first, 'successive edits use fresh files');

is($editor->keep_file, 0, 'reuse defaults to off');
is($editor->keep_file(1), 1, 'enable reuse');
my $kept = $editor->edit('text');
is(scalar $editor->edit('more'), $kept, 'editor sees the same filename on reuse');
is($editor->keep_file(0), 0, 'disable reuse');
isnt(scalar $editor->edit('text'), $kept, 'disabling reuse gives a fresh file');

$editor->editors(["$helper fail"]);
eval { $editor->edit('text') };
like($@, qr/Error in editor - exit val = 7,/, 'editor failure reports exit status');
