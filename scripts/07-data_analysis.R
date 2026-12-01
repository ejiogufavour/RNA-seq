library(DESeq2)
library("vsn")
library("RColorBrewer")
library("pheatmap")

count_df <- read.csv("results/featureCounts/clean_output.csv", header = T, sep = ",", row.names=1)

metadata <- read.table("results/meta-data.tsv", sep="\t", header = T, row.names=1)
metadata$Group <- factor(metadata$Group, levels = c("WT_Control", "WT_Case", "DKO_Control", "DKO_Case"))

#Check if all samples in the metadata file are present in our cts_df
check_samples_presence <- all(rownames(metadata) %in% colnames(count_df))
if(! check_samples_presence){
  stop("Error: Something went wrong, all samples present in metadata file are not present in featureCounts results.")
}


count_df <- count_df[, rownames(metadata)]

dds <- DESeqDataSetFromMatrix(countData = count_df,
                              colData = metadata,
                              design = ~ Group)

dds <- DESeq(dds)
resultsNames(dds)

vsd <- vst(dds, blind=TRUE)
rld <- rlog(dds, blind=TRUE)

meanSdPlot(assay(vsd))
meanSdPlot(assay(rld))

max_val <- 50
select <- order(rowMeans(counts(dds,normalized=TRUE)),
                decreasing=TRUE)
df <- as.data.frame(colData(dds)[, "Group", drop = FALSE])
df$Group <- factor(df$Group)
pheatmap(assay(vsd)[select[1:max_val],], cluster_rows=F, show_rownames=FALSE,
         cluster_cols=T, annotation_col=df)


sampleDists <- dist(t(assay(vsd)))
sampleDistMatrix <- as.matrix(sampleDists)
rownames(sampleDistMatrix) <- vsd$Group
colnames(sampleDistMatrix) <- NULL

colors <- colorRampPalette( rev(brewer.pal(9, "Blues")) )(255)
pheatmap(sampleDistMatrix,
         clustering_distance_rows=sampleDists,
         clustering_distance_cols=sampleDists,
         col=colors)


plotPCA(vsd, intgroup=c("Group"), ntop=1000)
