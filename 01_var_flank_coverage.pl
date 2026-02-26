#!/usr/bin/perl

use strict;
use warnings;

my $dir = $ARGV[0] || 'vcf';
my $type = '.vcf';

my $out1 = $ARGV[1] || 'ocr.pos.txt';
my $out2 = $ARGV[2] || 'ocr.bed';
my $out3 = $ARGV[3] || 'ocr.bedcov.txt';
my $out4 = $ARGV[4] || 'ocr.cov.txt';
my $tmp = "bedcov.tmp";

my %bed = ();
my $flank = 50;
my %cov = ();

my $bam="/Volumes/Barn/sai/bams";
my @list = ("PH1_NWAFU", "KSU1626", "H32-1P", "H34-2P", "H34-3G", "H36-2G", "H40-1P", "H41-4G", "H43-2P", "H51-3G", "H57-1G", "H61-1P");
my $bam_list = '';
foreach my $x (@list) {
	$bam_list .= " $bam/" . $x . ".nodup.bam";
}

vcf2bed();
system("samtools bedcov -Q 40 $out2 $bam_list > $out3");
system("cut -f4- $out3 > $tmp.1; paste $out1 $tmp.1 > $tmp.2");
coverage();
system("rm $tmp.1 $tmp.2");

sub coverage {
	open (IN, "$tmp.2") or die $!;
	open (OUT, ">$out4") or die $!;
	while (<IN>) {
		chomp;
		my @w = split /\t/, $_;
		for (my $i = 2; $i < @list+2; $i++) {
			$w[$i] = int($w[$i]/101+0.5);
		}
		my $line = join("\t", @w);
		print OUT $line, "\n";
	}
	close IN;
	close OUT;
}

sub vcf2bed {
	my $files = read_files($dir);
	foreach my $file (@$files) {
		read_vcf_pos($file);
	}
	open (OUT1, ">$out1") or die $!;
	open (OUT2, ">$out2") or die $!;
	foreach my $chr (sort keys %bed) {
		foreach my $pos (sort by_num keys $bed{$chr}) {
			print OUT1 $chr, "\t", $pos, "\n";
			my $start = $pos-$flank;
			my $end = $pos+$flank;
			$start = 1 if ($start <= 0);
			print OUT2 $chr, "\t", $start, "\t", $end, "\n";
		}
	}
	close OUT1;
	close OUT2;
}

sub read_vcf_pos {
	my $file = shift;
	open (IN, $file) or die "Cannot open $file: $!\n";
	while (<IN>) {
		chomp;
		next if /^\#/;
		next if /^Mt/;
		my @w = split /\t/;
		$bed{$w[0]}{$w[1]} = 1;
	}
	close IN;
}

sub read_files {
	my $dir = shift;
	my @files = ();
	opendir (DIR, $dir) or die "Cannot open $dir: $!\n";
	foreach my $file (sort readdir DIR) {
		next unless $file =~ /$type/;
		push @files, $dir . '/' . $file;
	}
	closedir DIR;
	return \@files;
}

sub by_num {
	$a <=> $b;
}
