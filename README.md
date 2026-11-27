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
requires a system install. Upstream CMake-only discovery is not implemented yet.
The system .pc must describe both the core and debugger and their dependencies.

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
