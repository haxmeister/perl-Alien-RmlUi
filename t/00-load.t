use strict;
use warnings;
use Test2::V0;
use Test::Alien::CPP;
use Alien::RmlUi;

alien_ok 'Alien::RmlUi';
is Alien::RmlUi->version, '6.3', 'native library version';
like Alien::RmlUi->install_type, qr/^(system|share)$/, 'installation type';
ok length(Alien::RmlUi->cflags), 'compiler flags';
ok length(Alien::RmlUi->libs), 'linker flags';
diag 'cflags: ' . Alien::RmlUi->cflags;
diag 'libs: ' . Alien::RmlUi->libs;
done_testing;
