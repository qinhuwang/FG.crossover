#!/usr/bin/perl

use strict;
use warnings;

my $dir = $ARGV[0] || 'vcf';
my $type = '.vcf';
my %anno = ();
my %cove = ();

my $vfc = 5;
my $qual = 50;
my $mq = 40;

my $dp = $ARGV[1] || 50;
my $af1 = $ARGV[2] || 1.0;
my $rat = $ARGV[3] || 0.6;

my $ref = $ARGV[4] || 'vcf/KSU1626.vcf';
my $cov = $ARGV[5] || 'ocr.cov.txt';
my $out = $ARGV[6] || 'ocr.hq.txt';

my $snv_only = 1;

#my $files = read_files($dir);
#my @files = @$files;
my @files = ("vcf/PH1.vcf", "vcf/KSU1626.vcf", "vcf/H32-1P.vcf", "vcf/H34-2P.vcf", "vcf/H34-3G.vcf", "vcf/H36-2G.vcf", "vcf/H40-1P.vcf", "vcf/H41-4G.vcf", "vcf/H43-2P.vcf", "vcf/H51-3G.vcf", "vcf/H57-1G.vcf", "vcf/H61-1P.vcf");

my $msg = "
Converting VCF files in directory \"$dir\":
@files;

Fitering parameters:
SNV only: $snv_only
Var flank coverage: $vfc
VCF QUAL >= 50
VCF   MQ >= $mq
 RER: DP >= $dp, mAF1 >= $af1
 ALT: DP >= $dp x $rat, mAF1 >= $af1 x $rat
\n";
print $msg;

open (OUT, ">$out") or die $!;
print OUT "\t";
foreach my $file (@files) {
	print OUT "\t$file";
	load_anno($file);
}
print OUT "\n";

load_cov($cov);

my $total = 0;
my $hq = 0;

foreach my $chr (sort keys %anno) {
	next if ($chr eq 'Mt');
	foreach my $pos (sort by_num keys $anno{$chr}) {
		my $record = $chr . "\t" . $pos;
		$total++;
		foreach my $file (@files) {
			if (exists $anno{$chr}{$pos}{$file}) {
				if ($chr eq 'Chr') {
					$record .= "\t" . $file;
				} else {
					if (!exists $anno{$chr}{$pos}{$ref}{'type'}) {
						print STDERR "Ignore: [Non-ref, Specific variant] ", "$ref NA vs $file $chr $pos $anno{$chr}{$pos}{$file}{'ref'}>$anno{$chr}{$pos}{$file}{'alt'}", "\n";
						last;
					}
					if ($anno{$chr}{$pos}{$ref}{'type'} ne $anno{$chr}{$pos}{$file}{'type'}) {
						print STDERR "Ignore: [Ref and non-ref, Different variant type] ", "$ref $chr $pos $anno{$chr}{$pos}{$ref}{'ref'}>$anno{$chr}{$pos}{$ref}{'alt'} vs $file $chr $pos $anno{$chr}{$pos}{$file}{'ref'}>$anno{$chr}{$pos}{$file}{'alt'}", "\n";
						last;
					}

					if ($snv_only) {
						if ($anno{$chr}{$pos}{$ref}{'type'} eq 'indel') {
							print STDERR "Ignore: [INDEL] ", "$ref $chr $pos INDEL", "\n";
							last;
						}
						if ($anno{$chr}{$pos}{$file}{'type'} eq 'indel') {
							print STDERR "Ignore: [INDEL] ", "$file $chr $pos INDEL", "\n";
							last;
						}
					}

					# ref vcf qc
					if ($anno{$chr}{$pos}{$ref}{'type'} eq 'indel') {
						if ($anno{$chr}{$pos}{$ref}{'idv'} < $dp) {
							print STDERR "Ignore: [Ref, Low IDV]", "$ref $chr $pos IDV -> $anno{$chr}{$pos}{$ref}{'idv'}", "\n";
							last;
						}
						if ($anno{$chr}{$pos}{$ref}{'imf'} < $af1) {
							print STDERR "Ignore: [Ref, Low IMF]", "$ref $chr $pos IMF -> $anno{$chr}{$pos}{$ref}{'imf'}", "\n";
							last;
						}
					}
					if ($anno{$chr}{$pos}{$ref}{'qual'} < $qual) {
						print STDERR "Ignore: [Ref, Low QUAL]", "$ref $chr $pos QUAL -> $anno{$chr}{$pos}{$ref}{'qual'}", "\n";
						last;
					}
					if ($anno{$chr}{$pos}{$ref}{'mq'} < $mq) {
						print STDERR "Ignore: [Ref, Low MQ]", "$ref $chr $pos MQ -> $anno{$chr}{$pos}{$ref}{'mq'}", "\n";
						last;
					}
					if ($anno{$chr}{$pos}{$ref}{'dp'} < $dp) {
						print STDERR "Ignore: [Ref, Low DP]", "$ref $chr $pos DP -> $anno{$chr}{$pos}{$ref}{'dp'}", "\n";
						last;
					}
					if ($anno{$chr}{$pos}{$ref}{'sdp4'} < $dp) {
						print STDERR "Ignore: [Ref, Low sDP4]", "$ref $chr $pos sDP4 -> $anno{$chr}{$pos}{$ref}{'sdp4'}", "\n";
						last;
					}
					if ($anno{$chr}{$pos}{$ref}{'maf1'} < $af1) {
						print STDERR "Ignore: [Ref, Low mAF1]", "$ref $chr $pos mAF1 -> $anno{$chr}{$pos}{$ref}{'maf1'}", "\n";
						last;
					}
					if ($cove{$chr}{$pos}{$ref} < $vfc) {
						print STDERR "Ignore: [Ref, Low flank coverage]", "$ref $chr $pos cov -> $cove{$chr}{$pos}{$ref}", "\n";
						last;
					}

					# alt vcf_qc: >= ($ratio) x ref_qc
					if ($anno{$chr}{$pos}{$file}{'type'} eq 'indel') {
						if ($anno{$chr}{$pos}{$file}{'idv'} < $rat * $dp) {
							print STDERR "Ignore: [Non-ref, Low IDV]", "$file $chr $pos IDV -> $anno{$chr}{$pos}{$file}{'idv'}", "\n";
							last;
						}
						if ($anno{$chr}{$pos}{$file}{'imf'} < $rat * $af1) {
							print STDERR "Ignore: [Non-ref, Low IMF]", "$file $chr $pos IMF -> $anno{$chr}{$pos}{$file}{'imf'}", "\n";
							last;
						}
					}
					if ($anno{$chr}{$pos}{$file}{'qual'} < $qual) {
						print STDERR "Ignore: [Non-ref, Low QUAL]", "$file $chr $pos QUAL -> $anno{$chr}{$pos}{$file}{'qual'}", "\n";
						last;
					}
					if ($anno{$chr}{$pos}{$file}{'mq'} < $mq) {
						print STDERR "Ignore: [Non-ref, Low MQ]", "$file $chr $pos MQ -> $anno{$chr}{$pos}{$file}{'mq'}", "\n";
						last;
					}
					if ($anno{$chr}{$pos}{$file}{'dp'} < $rat * $dp) {
						print STDERR "Ignore: [Non-ref, Low DP]", "$file $chr $pos DP -> $anno{$chr}{$pos}{$file}{'dp'}", "\n";
						last;
					}
					if ($anno{$chr}{$pos}{$file}{'sdp4'} < $rat * $dp) {
						print STDERR "Ignore: [Non-ref, Low sDP4]", "$file $chr $pos sDP4 -> $anno{$chr}{$pos}{$file}{'sdp4'}", "\n";
						last;
					}
					if ($anno{$chr}{$pos}{$file}{'maf1'} < $rat * $af1) {
						print STDERR "Ignore: [Non-ref, Low mAF1]", "$file $chr $pos mAF1 -> $anno{$chr}{$pos}{$file}{'maf1'}", "\n";
						last;
					}
					if ($cove{$chr}{$pos}{$file} < $vfc) {
						print STDERR "Ignore: [Non-ref, Low flank coverage]", "$file $chr $pos cov -> $cove{$chr}{$pos}{$file}", "\n";
						last;
					}
					$record .=  "\t" . $anno{$chr}{$pos}{$file}{'ref'} . ">" . $anno{$chr}{$pos}{$file}{'alt'};
				}
			} else {
				if ($cove{$chr}{$pos}{$file} < $vfc) {
					print STDERR "Ignore: [No variant called, Low flank coverage]", "$file $chr $pos cov -> $cove{$chr}{$pos}{$file}", "\n";
					last;
				}
				$record .= "\t-";
			}
		}
		my @count = split /\s+/, $record;
		if (@count == @files + 2) {
			print OUT "$record\n";
			$hq++;
		}
	}
}
close OUT;

print "Number of varaints: $total\n";
print "High quality varaints: $hq\n";

sub load_cov {
	my $cov_file = shift;
	open (IN, $cov_file) or die "Cannot open $cov_file: $!\n";
	while (<IN>) {
		chomp;
		next if /^\#/;
		my @w = split /\t/;
		for (my $i = 0; $i < 12; $i++) {
			my $file = $files[$i];
				$cove{$w[0]}{$w[1]}{$file} = $w[$i+2];

		}
	}
	close IN;
}

sub load_anno {
	my $file = shift;
	open (IN, $file) or die "Cannot open $file: $!\n";
	while (<IN>) {
		chomp;
		next if /^\#/;
		my @w = split /\t/;
		my $info = $w[7];
		my $var = undef;
		if (is_indel($info)) {
			$var = parse_indel($info);
			$anno{$w[0]}{$w[1]}{$file}{'type'} = 'indel';
			$anno{$w[0]}{$w[1]}{$file}{'idv'} = $var->{'IDV'};
			$anno{$w[0]}{$w[1]}{$file}{'imf'} = $var->{'IMF'};
		} else {
			$var = parse_snv($info);
			$anno{$w[0]}{$w[1]}{$file}{'type'} = 'snp';
		}
		my @dp4 = split /\,/, $var->{'DP4'};
		my $alt = sum($dp4[2], $dp4[3]);
		my $tot = sum(@dp4);
		my $maf1 = $alt/$tot;
		$anno{$w[0]}{$w[1]}{$file}{'ref'} = $w[3];
		$anno{$w[0]}{$w[1]}{$file}{'alt'} = $w[4];
		$anno{$w[0]}{$w[1]}{$file}{'qual'} = $w[5];
		$anno{$w[0]}{$w[1]}{$file}{'maf1'} = $maf1;
		$anno{$w[0]}{$w[1]}{$file}{'sdp4'} = $tot;
		$anno{$w[0]}{$w[1]}{$file}{'dp'} = $var->{'DP'};
		$anno{$w[0]}{$w[1]}{$file}{'mq'} = $var->{'MQ'};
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
	return @files;
}

sub by_num {
	$a <=> $b;
}

sub is_indel {
	my $info = shift;
	if ($info =~ /INDEL/) {
		return 1;
	} else {
		return 0;
	}
}

sub parse_indel {
	my $info =  shift;
	my %indel = ();
	my @f = split /\;/, $info;
	$indel{'IDV'} = 0;
	$indel{'IMF'} = 0;
	$indel{'DP'} = 0;
	$indel{'AF1'} = 0;
	$indel{'DP4'} = undef;
	foreach my $item (@f) {
		if ($item =~ /IDV\=(\S+)/) {
			$indel{'IDV'} = $1;
		}
		if ($item =~ /IMF\=(\S+)/) {
			$indel{'IMF'} = $1;
		}
		if ($item =~ /DP\=(\S+)/) {
			$indel{'DP'} = $1;
		}
		if ($item =~ /AF1\=(\S+)/) {
			$indel{'AF1'} = $1;
		}
		if ($item =~ /DP4\=(\S+)/) {
			$indel{'DP4'} = $1;
		}
		if ($item =~ /MQ\=(\S+)/) {
			$indel{'MQ'} = $1;
		}
	}
	return \%indel;
}

sub parse_snv {
	my $info =  shift;
	my %snv = ();
	my @f = split /\;/, $info;
	$snv{'DP'} = 0;
	$snv{'AF1'} = 0;
	$snv{'DP4'} = undef;
	foreach my $item (@f) {
		if ($item =~ /DP\=(\S+)/) {
			$snv{'DP'} = $1;
		}
		if ($item =~ /AF1\=(\S+)/) {
			$snv{'AF1'} = $1;
		}
		if ($item =~ /DP4\=(\S+)/) {
			$snv{'DP4'} = $1;
		}
		if ($item =~ /MQ\=(\S+)/) {
			$snv{'MQ'} = $1;
		}
	}
	return \%snv;
}

sub sum {
	my @array = @_;
	my $sum = 0;
	foreach my $num (@array) {
		$sum += $num;
	}
	return $sum;
}
