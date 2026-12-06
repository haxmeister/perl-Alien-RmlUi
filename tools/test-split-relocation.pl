#!/usr/bin/env perl
# After a full-prefix move, move each dependency again to a separate prefix.
use strict;
use warnings;
use Config;
use Cwd qw(abs_path);
use File::Basename qw(dirname);
use File::Copy qw(move);
use File::Find qw(find);
use File::Path qw(make_path);
use File::Spec;
use FindBin;
my $prefix = abs_path(shift // die "Usage: $0 INSTALL_BASE\n");
my @libs;
for my $name (qw(FreeType LunaSVG)) {
    my $target = "$prefix-$name";
    die "Target exists: $target" if -e $target;
    my @paths;
    find({ no_chdir => 1, wanted => sub {
        my $file = $File::Find::name;
        if ($file =~ m{/(?:Alien/\Q$name\E(?:\.pm)?|auto/share/dist/Alien-\Q$name\E)$}) {
            push @paths, $file;
            $File::Find::prune = 1 if -d $file;
        }
    }}, "$prefix/lib/perl5");
    die "No installed Alien::$name" unless @paths;
    for my $old (@paths) {
        my $new = File::Spec->catfile($target, File::Spec->abs2rel($old, $prefix));
        make_path(dirname($new));
        move($old, $new) or die "Move $old to $new: $!";
    }
    push @libs, "$target/lib/perl5";
}
local $ENV{PERL5LIB} = join $Config{path_sep}, @libs,
    grep { length } ($ENV{PERL5LIB} // '');
system($^X, "$FindBin::Bin/test-installed.pl", $prefix) == 0
    or die "Separate dependency relocation failed\n";
