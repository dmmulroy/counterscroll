#!/bin/sh
# Runs a command with a time limit and no input: scripts/limit.sh SECONDS COMMAND [ARG...]
# macOS has no `timeout`. When time is up the command's whole process group is killed, so nothing
# it started is left behind, and the exit status is 124.
exec /usr/bin/perl -e '
    my $limit = shift;
    defined(my $pid = fork) or die "fork: $!";
    if (!$pid) { setpgrp(0, 0); open(STDIN, "<", "/dev/null"); exec @ARGV or exit 127 }
    setpgrp($pid, $pid);
    my $stop = sub { kill "TERM", -$pid; select(undef, undef, undef, 0.5); kill "KILL", -$pid; waitpid($pid, 0) };
    $SIG{ALRM} = sub { $stop->(); print STDERR "limit: stopped after ${limit}s: @ARGV\n"; exit 124 };
    $SIG{INT} = $SIG{TERM} = $SIG{HUP} = sub { $stop->(); exit 130 };
    alarm $limit;
    waitpid($pid, 0);
    exit($? & 127 ? 128 + ($? & 127) : $? >> 8);
' "$@"
