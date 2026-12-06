package Alien::RmlUi;

use strict;
use warnings;
use parent 'Alien::Base';

our $VERSION = '0.04';

# Alien::Base relocates our own native prefix. Also relocate the prefix
# of bundled native dependencies independently of our installation.
sub _flags {
    my ($class, $key) = @_;
    my $flags = $class->SUPER::_flags($key);
    for my $dependency (['Alien::FreeType', 'freetype_prefix'], ['Alien::LunaSVG', 'lunasvg_prefix']) {
        my ($module, $key) = @$dependency;
        my $old = $class->runtime_prop->{$key};
        next unless defined $flags && defined $old;
        (my $file = "$module.pm") =~ s{::}{/}g;
        require $file;
        die "Alien::RmlUi was built with bundled $module; reinstall Alien::RmlUi after changing that dependency\n"
            unless $module->install_type eq 'share';
        my $new = $module->dist_dir;
        if ($old ne $new) {
            $flags = join ' ', map {
                my $flag = $_;
                $flag =~ s{^(-I|-L)?\Q$old\E(?=/|$)}{($1 // '') . $new}e;
                $flag =~ s/(\s)/\\$1/g;
                $flag;
            } $class->split_flags($flags);
        }
    }
    return $flags;
}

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
default FreeType font engine. L<Alien::FreeType> supplies the font library,
using a system installation or a bundled build. A C++17 compiler is required.
The consuming distribution must use a compatible C++ compiler and linker.

System discovery supports installations with a compatible C<rmlui.pc>
describing both libraries. On Linux, the fallback uses the upstream CMake
package and runs a native compile/link/initialization probe. The fallback
requires CMake 3.16 or newer on PATH and a GNU-style linker. Set
C<CMAKE_PREFIX_PATH> or C<RmlUi_DIR> for a nonstandard native prefix.

=head1 SEE ALSO

L<Alien::Base>, L<Alien::Build>, L<Alien::FreeType>, L<https://github.com/mikke89/RmlUi>

=head1 LICENSE

MIT. See LICENSE. Upstream and third-party notices are installed with the
bundled libraries.

=cut
