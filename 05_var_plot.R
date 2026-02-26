# global settings

myc <- c("gray20", "mediumseagreen", "deeppink")
height <- 0.035
space  <- 0.010

max_refseq_num <- 4
chr1 <- c(1, 11760829)
chr2 <- c(1,  8998191)
chr3 <- c(1,  7793470)
chr4 <- c(1,  9395113)

g2s <- read.table("FG.2speed_block.2021.txt", header = T)
fsc <- c("#FFE7BA", NULL)
#fsc <- c("#CBF3F0", NULL)
# Green: KSU3639, Gray: PH1
#mlc <- c("mediumseagreen", "gray20", "deeppink")
#mlc<-c("mediumseagreen", "wheat", "white")
mlc <- c("#2EC4B6", "#CBF3F0", "#FF9F1C")
#mlc <- c("#2EC4B6", "#FFE7BA", "#FF9F1C")

#-------------------------------------------------------------------------
# Add chr Function
#-------------------------------------------------------------------------
addchr <- function(chr_num, chr_pos, ...) {
  
  #rect(g2s$start[g2s$chr == chr_num]/10^6, chr_pos+9.25*intvl, g2s$end[g2s$chr == chr_num]/10^6, chr_pos+8+2*space,
  #     col = fsc[g2s$colorcode[g2s$chr == chr_num]], lend = 1, border = NA)
  
  rect(g2s$start[g2s$chr == chr_num]/10^6, chr_pos-0.52, g2s$end[g2s$chr == chr_num]/10^6, chr_pos+0.03,
       col = fsc[g2s$colorcode[g2s$chr == chr_num]], lend = 2, border = 1, lty = 3)  
}

#-------------------------------------------------------------------------
# Add track Function
#-------------------------------------------------------------------------
addtrack <- function(name, chr_num, track_pos, track_col, ...) {

  dat<-read.table(paste0("bundle_ocr/", name, ".bundle.txt"), head=T)
  
  rect(dat$start[dat$chr == chr_num]/10^6, track_pos+space, dat$end[dat$chr == chr_num]/10^6, track_pos+space+height,
       col = mlc[as.numeric(dat$type[dat$chr == chr_num])], lend = 2, border = mlc[as.numeric(dat$type[dat$chr == chr_num])])

  text(-0.5, track_pos+space+height/2, name, cex = 0.8, adj = 0)
  
}

pdf("FG.outcross.ocr.pdf", width = 15, height = 9.27)
par(mar=c(0,2,3,1), xpd = T)
# declare max range
plot(0, 0, xlim = chr1/10^6, ylim = c(1.1, 3.65), axes = F, pch = NA, xlab = NA, ylab = NA)

addchr("Chr1", 3.65)
addtrack("ocr.1", "Chr1", 3.60)
addtrack("ocr.2", "Chr1", 3.55)
addtrack("ocr.3", "Chr1", 3.50)
addtrack("ocr.4", "Chr1", 3.45)
addtrack("ocr.5", "Chr1", 3.40)
addtrack("ocr.6", "Chr1", 3.35)
addtrack("ocr.7", "Chr1", 3.30)
addtrack("ocr.8", "Chr1", 3.25)
addtrack("ocr.9", "Chr1", 3.20)
addtrack("ocr.10","Chr1", 3.15)

addchr("Chr2", 2.95)
addtrack("ocr.1", "Chr2", 2.90)
addtrack("ocr.2", "Chr2", 2.85)
addtrack("ocr.3", "Chr2", 2.80)
addtrack("ocr.4", "Chr2", 2.75)
addtrack("ocr.5", "Chr2", 2.70)
addtrack("ocr.6", "Chr2", 2.65)
addtrack("ocr.7", "Chr2", 2.60)
addtrack("ocr.8", "Chr2", 2.55)
addtrack("ocr.9", "Chr2", 2.50)
addtrack("ocr.10","Chr2", 2.45)

addchr("Chr3", 2.25)
addtrack("ocr.1", "Chr3", 2.20)
addtrack("ocr.2", "Chr3", 2.15)
addtrack("ocr.3", "Chr3", 2.10)
addtrack("ocr.4", "Chr3", 2.05)
addtrack("ocr.5", "Chr3", 2.00)
addtrack("ocr.6", "Chr3", 1.95)
addtrack("ocr.7", "Chr3", 1.90)
addtrack("ocr.8", "Chr3", 1.85)
addtrack("ocr.9", "Chr3", 1.80)
addtrack("ocr.10","Chr3", 1.75)

addchr("Chr4", 1.55)
addtrack("ocr.1", "Chr4", 1.50)
addtrack("ocr.2", "Chr4", 1.45)
addtrack("ocr.3", "Chr4", 1.40)
addtrack("ocr.4", "Chr4", 1.35)
addtrack("ocr.5", "Chr4", 1.30)
addtrack("ocr.6", "Chr4", 1.25)
addtrack("ocr.7", "Chr4", 1.20)
addtrack("ocr.8", "Chr4", 1.15)
addtrack("ocr.9", "Chr4", 1.10)
addtrack("ocr.10","Chr4", 1.05)

axis(3, xlim = chr1/10^6, cex.axis = 0.8)
text(12.25, 3.845, "Mb", cex = 0.8)

text(-0.7, 3.40, "I")
text(-0.7, 2.70, "II")
text(-0.7, 2.00, "III")
text(-0.7, 1.30, "IV")
text(8.75, 1.30, "rDNA array")

dev.off()
