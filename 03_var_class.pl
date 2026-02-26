#!/usr/bin/perl

use strict;
use warnings;

my $table = $ARGV[0] || "ocr.hq.txt";
my $col = $ARGV[1] || 14;
my $out1 = $ARGV[2] || "ocr.hq.class.txt";
my $out2 = $ARGV[2] || "ocr.hq.class.clean.txt";

open (IN, $table) or die $!;
open (OUT1, ">$out1") or die $!;
open (OUT2, ">$out2") or die $!;

my ($a, $b, $c);
my $code = '';
my $count = 0;

while (<IN>) {
	chomp;
	if (/^\t/) {
		print OUT1 $_, "\tstr\tnum\n";
		print OUT2 "chr\tpos\tocr.1\tocr.2\tocr.3\tocr.4\tocr.5\tocr.6\tocr.7\tocr.8\tocr.9\tocr.10\n";
		next;
	}
	my $space = (s/\-/\-/g);
	next if ($space == $col - 2);
	my @w = split /\t/;
	($a, $b) = ($w[2], $w[3]);
	for (my $i = 4; $i < $col; $i += 1) {
		$c = $w[$i];
		# constant (a = b), a = b = c
		if ($a eq $b & $a eq $c) {
			$code .= '.';
		# constant (a = b), a = b != c)
		} elsif ($a eq $b & $a ne $c) {
			$code .= 'M';
		# variant (a != b), c = a
		} elsif ($a ne $b & $c eq $a) {
			$code .= 'P';
		# variant (a != b), c = b
		} elsif ($a ne $b & $c eq $b) {
			$code .= 'G';
		# variant (a != b), c != a, c != b
		} elsif ($a ne $b & $c ne $a & $c ne $b) {
			$code .= 'M';
		} else {
			$code .= 'U';
		}
	}
	#if ($code =~ /U/) {
	#	$code = '';
	#	next;
	#}
	$count = count_M($code);
	if ($code =~ /P/ or $code =~ /G/) {
		$count = 0;
	}
	if ($count == 1) {
		print OUT1 "$_\t$code\t$count\n";
	} else {
		print OUT1 "$_\t$code\t0\n";
		print OUT2 "$w[0]\t$w[1]\t" . str2col($code) . "\n";
	}
	$count = 0;
	$code = '';
}
close IN;
close OUT1;
close OUT2;

sub count_M {
	my $str = shift;
	my $n = ($str =~ s/M/M/g);
	if ($n > 0) {
		return $n;
	} else {
		return 0;
	}
}

sub str2col {
	my $str = shift;
	my @w = split //, $str;
	my $col = join "\t", @w;
	return $col;
}
