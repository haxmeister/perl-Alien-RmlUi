package Alien::RmlUi;

use strict;
use warnings;
use parent 'Alien::Base';

our $VERSION = '0.01';

1;

__END__

=head1 NAME

Alien::RmlUi - Find or build the RmlUi C++ user interface library

=head1 SYNOPSIS

    use Alien::RmlUi;
    print Alien::RmlUi->version, "\n";
    print Alien::RmlUi->cflags, "\n";
    print Alien::RmlUi->libs, "\n";

=head1 DESCRIPTION

Provides RmlUi 6.3 core and debugger to Perl distributions that need to
compile and link C++ code. It is not a Perl binding and does not provide
a window, graphics backend, or event loop.

The bundled build uses static, position-independent libraries and the
default FreeType font engine. A C++17 compiler, compatible FreeType
development files, and pkg-config metadata for FreeType are required.
The consuming distribution must use a compatible C++ compiler and linker.

System discovery initially supports installations with a compatible
C<rmlui.pc> describing both libraries. An upstream CMake-only installation
is not automatically detected yet.

=head1 SEE ALSO

L<Alien::Base>, L<Alien::Build>, L<https://github.com/mikke89/RmlUi>

=head1 LICENSE

MIT. See LICENSE. Upstream and third-party notices are installed with the
bundled libraries.

=cut
