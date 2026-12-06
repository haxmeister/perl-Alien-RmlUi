use strict;
use warnings;
use Module::CPANTS::Analyse;
my $archive = shift or die "Usage: perl tools/check-kwalitee.pl ARCHIVE\n";
my $analyser = Module::CPANTS::Analyse->new({ dist => $archive });
my $result = $analyser->run;
my $metrics = $result->{kwalitee} or die "No Kwalitee results\n";
my @core = grep { !$_->{needs_db} } $analyser->mck->get_indicators('core');
die "No core metrics found\n" unless @core;
my $failed = 0;
for my $indicator (sort { $a->{name} cmp $b->{name} } @core) {
    my $name = $indicator->{name};
    print(($metrics->{$name} ? 'PASS' : 'FAIL'), " $name\n");
    if (!$metrics->{$name}) {
        print "  $result->{error}{$name}\n" if defined $result->{error}{$name};
        ++$failed;
    }
}
die "$failed core Kwalitee checks failed\n" if $failed;
print 'All ', scalar(@core), " locally evaluable core Kwalitee checks passed\n";
