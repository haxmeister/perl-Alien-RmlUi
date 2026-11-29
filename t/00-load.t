use strict;
use warnings;
use Test2::V0;
use Test::Alien::CPP;
use Alien::RmlUi;

alien_ok 'Alien::RmlUi';
is(Alien::RmlUi->version, '6.3', 'native library version');
like(Alien::RmlUi->install_type, qr/^(system|share)$/, 'installation type');
my $cflags = Alien::RmlUi->cflags // '';
my $libs   = Alien::RmlUi->libs // '';
ok($cflags =~ /\S/, 'compiler flags');
ok($libs =~ /\S/, 'linker flags');
diag 'cflags: ' . $cflags;
diag 'libs: ' . $libs;
done_testing;
