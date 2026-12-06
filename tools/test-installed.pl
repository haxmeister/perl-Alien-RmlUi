#!/usr/bin/env perl
use strict;
use warnings;
use Config;
use Cwd qw(abs_path getcwd);
use File::Spec;
use File::Temp qw(tempdir);
use FindBin;

my $prefix = shift // die "Usage: $0 INSTALL_BASE\n";
die "Unexpected arguments\n" if @ARGV;
$prefix = abs_path($prefix) // die "No such prefix: $prefix\n";
my $lib = File::Spec->catdir($prefix, 'lib', 'perl5');
die "No installed Perl library at $lib\n" unless -d $lib;
my @tests = map { File::Spec->catfile($FindBin::Bin, '..', 't', $_) }
    qw(00-load.t 01-native.t 02-svg.t);
@tests = map { abs_path($_) } @tests;

my $work = tempdir(CLEANUP => 1);
my $old = getcwd();
chdir $work or die "chdir $work: $!";
local $ENV{PERL5LIB} = join $Config{path_sep},
    $lib, grep { length } ($ENV{PERL5LIB} // '');
local $ENV{PERL5OPT} = '';
local $ENV{RMLUI_TEST_PREFIX} = $prefix;

my $check = <<'PERL';
use Cwd qw(abs_path);
use File::Spec;
use Alien::RmlUi;
my $prefix = abs_path($ENV{RMLUI_TEST_PREFIX});
my $module = abs_path($INC{'Alien/RmlUi.pm'});
my $relative = File::Spec->abs2rel($module, $prefix);
die "Wrong Alien::RmlUi loaded: $module\n"
    if File::Spec->file_name_is_absolute($relative)
    || $relative =~ /^\.\.(?:[\\\/]|$)/;
print "Loaded installed module: $module\n";
if (Alien::RmlUi->install_type eq 'share') {
    my $dist = abs_path(Alien::RmlUi->dist_dir);
    my $rel = File::Spec->abs2rel($dist, $prefix);
    die "Wrong native share directory: $dist\n"
        if File::Spec->file_name_is_absolute($rel) || $rel =~ /^\.\.(?:[\\\/]|$)/;
    print "Native share directory: $dist\n";
}
PERL
# A multiline -e argument is not reliably passed through the Windows
# command-line quoting rules. Write the child programs to real files.
sub write_child {
    my ($name, $source) = @_;
    my $path = File::Spec->catfile($work, $name);
    open my $fh, '>', $path or die "Cannot write $path: $!";
    print {$fh} $source or die "Cannot write $path: $!";
    close $fh or die "Cannot close $path: $!";
    return $path;
}

my $check_file = write_child('check-installation.pl', $check);
my $status = system { $^X } $^X, $check_file;
if ($status == 0) {
    my $harness = write_child('run-tests.pl', "use Test::Harness;\nruntests(\@ARGV);\n");
    $status = system { $^X } $^X, $harness, @tests;
}
chdir $old or die "chdir $old: $!";
die "Installed distribution test failed (status $status)\n" if $status != 0;
print "Installed distribution test passed.\n";
