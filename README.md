# Alien::RmlUi

Find or build the RmlUi C++ user interface library for Perl distributions.

**Development status:** Initial implementation; not yet released to CPAN.

## Requirements

- Perl 5.16 or later, a C++17 compiler compatible with the consuming XS module.
- FreeType development files and pkg-config (including freetype2.pc).
- CMake (managed by Alien::Build's CMake plugin).

On Debian/Ubuntu: `sudo apt install build-essential cmake pkg-config libfreetype-dev`.
On Arch Linux: `sudo pacman -S base-devel cmake freetype2 pkgconf`.
On macOS: `brew install cmake pkgconf freetype` and Xcode command-line tools.

## Build and test

    cpanm --installdeps .
    perl Makefile.PL
    make
    make test

For a fresh build from the pinned source release, set ALIEN_INSTALL_TYPE=share
when configuring. For a compatible existing rmlui.pc, ALIEN_INSTALL_TYPE=system
requires a system install. The system .pc must describe both the core and debugger and their dependencies.
On Linux, if pkg-config discovery fails, the build also tries upstream's
CMake package using a C++17 compile/link/run probe. Set `CMAKE_PREFIX_PATH`
or `RmlUi_DIR` for a nonstandard native install. This fallback requires
CMake 3.16+ on PATH and a GNU-style linker; other platforms fall back to
pkg-config or a share build. A failed probe falls back to a share build
unless a system install was explicitly requested.

## Installed and relocation test

    prefix=$(mktemp -d)
    make realclean
    ALIEN_INSTALL_TYPE=share perl Makefile.PL INSTALL_BASE="$prefix"
    make
    make test
    make install
    mv "$prefix" "$prefix-relocated"
    perl tools/test-installed.pl "$prefix-relocated"

The script runs the native tests from a temporary working directory and
checks that the module and native share directory are loaded from the
new installation rather than the source tree.

FreeType remains a system development dependency: no suitable published
Alien::FreeType distribution has been identified. Building FreeType as a
separate Alien distribution is a possible follow-up, not a prerequisite
implemented here.

## Usage

    use Alien::RmlUi;
    print Alien::RmlUi->version, "\n";
    print Alien::RmlUi->cflags, "\n";
    print Alien::RmlUi->libs, "\n";

Use a C++ compiler and linker for consuming XS distributions. The share build
uses static position-independent libraries so the XS module does not need to
locate RmlUi shared libraries at runtime. FreeType remains a system dependency.
The native smoke test builds and loads an XS module that calls both libraries.

This distribution does not expose a Perl UI API. Rendering, input and event
loops are outside the scope of this package. Windows is not validated.

## Upstream resources

- [RmlUi 6.3 source](https://github.com/mikke89/RmlUi/tree/6.3)
- [CMake build documentation](https://mikke89.github.io/RmlUiDoc/pages/cpp_manual/building_with_cmake.html)
- [Alien::Build CMake plugin](https://metacpan.org/pod/Alien::Build::Plugin::Build::CMake)
- [Alien::Build author guide](https://metacpan.org/pod/Alien::Build::Manual::AlienAuthor)

MIT license. Upstream license notices are preserved in the installed share directory.
