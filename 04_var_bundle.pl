#!/usr/bin/perl

use strict;
use warnings;

my $file = $ARGV[0] || "ocr.hq.class.clean.txt";
my $dir = "bundle_ocr";

my $list = `head -1 $file`;
$list =~ s/\n//g;
my @list = split /\t/, $list;

system("mkdir -p $dir");

for (my $i = 0; $i < @list - 2; $i++) {
	my $col = $i + 3;
	my $sfile = $dir . "/". $list[$col-1] . ".state.txt";
	my $bfile = $dir . "/". $list[$col-1] . ".bundle.txt";
	system("cut -f1,2,$col $file > $sfile");
	var_bundle($sfile, $bfile);
}

sub var_bundle {
	my $in_file = shift;
	my $ou_file = shift;
	my ($last_chr, $last_pos, $last_state) = ('', '', '', '');
	my ($curr_chr, $curr_pos, $curr_state) = ('', '', '', '');
	my ($chr, $start, $end, $state) = ('', '', '');
	my $count = 0;
	open (IN, $in_file) or die $!;
	open (OU, ">$ou_file") or die $!;
	print OU "chr\tstart\tend\tcount\tlen\ttype\n";
	while (<IN>) {
		chomp;
		next if (/^\s*$/);
		next if (/^chr\t/);
		next if (/\tM/);
		next if (/\t\./);
		($curr_chr, $curr_pos, $curr_state) = split /\t/;
		if ($chr eq '') {
			($last_chr, $last_pos, $last_state) = ($curr_chr, $curr_pos, $curr_state);
			$count = 1;
			($chr, $start, $end, $state) = ($curr_chr, $curr_pos, $curr_pos, $curr_state);
		} else {
			if ($curr_chr eq $last_chr) {
				if ($curr_state ne $last_state) {
					print OU $chr, "\t", $start, "\t", $end, "\t", $count, "\t", $end-$start, "\t", $state, "\n";
					($last_chr, $last_pos, $last_state) = ($curr_chr, $curr_pos, $curr_state);
					$count = 1;
					($chr, $start, $end, $state) = ($curr_chr, $curr_pos, $curr_pos, $curr_state);
				} else {
					$end = $curr_pos;
					$count++;
					($last_chr, $last_pos, $last_state) = ($curr_chr, $curr_pos, $curr_state);
				}
			} else {
				print OU $chr, "\t", $start, "\t", $end, "\t", $count, "\t", $end-$start, "\t", $state, "\n";
				($last_chr, $last_pos, $last_state) = ($curr_chr, $curr_pos, $curr_state);
				$count = 1;
				($chr, $start, $end, $state) = ($curr_chr, $curr_pos, $curr_pos, $curr_state);
			}
		}
	}
	print OU $chr, "\t", $start, "\t", $end, "\t", $count, "\t", $end-$start, "\t", $state, "\n";
	close IN;
	close OU;
}

