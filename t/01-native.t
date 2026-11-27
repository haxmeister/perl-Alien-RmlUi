use strict;
use warnings;
use Test2::V0;
use Test::Alien::CPP;
use Alien::RmlUi;

alien_ok 'Alien::RmlUi';
my $xs = do { local $/; <DATA> };
xs_ok $xs, with_subtest {
    my ($module) = @_;
    like $module->native_version, qr/^6\.3(?:$|[. -])/, 'version from native code';
    ok $module->smoke, 'initialise core, call debugger, shutdown';
};
done_testing;

__DATA__
#include <RmlUi/Core.h>
#include <RmlUi/Debugger.h>
#include "EXTERN.h"
#include "perl.h"
#include "XSUB.h"

MODULE = TA_MODULE PACKAGE = TA_MODULE

PROTOTYPES: DISABLE

SV *
native_version()
    CODE:
        {
            const auto version = Rml::GetVersion();
            RETVAL = newSVpvn(version.data(), version.size());
        }
    OUTPUT:
        RETVAL

int
smoke()
    CODE:
        RETVAL = 0;
        if (Rml::Initialise()) {
            RETVAL = Rml::GetNumContexts() == 0 && !Rml::Debugger::IsVisible();
            Rml::Shutdown();
        }
    OUTPUT:
        RETVAL
