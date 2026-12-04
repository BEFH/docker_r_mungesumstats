FROM mambaorg/micromamba:2.10.0
COPY --chown=micromamba:micromamba R.yaml /tmp/env.yaml
RUN micromamba install -y -n base -f /tmp/env.yaml && \
    micromamba clean --all --yes
ARG MAMBA_DOCKERFILE_ACTIVATE=1
ARG DBSNP_VERSION=155
RUN case "$DBSNP_VERSION" in \
        144) builds=GRCh37 ;; \
        155) builds="GRCh37 GRCh38" ;; \
        *) echo "Unsupported DBSNP_VERSION: $DBSNP_VERSION" >&2; exit 1 ;; \
    esac && \
    for build in $builds; do \
        Rscript -e 'options(timeout=1800); version <- commandArgs(trailingOnly=TRUE)[1]; build <- commandArgs(trailingOnly=TRUE)[2]; BiocManager::install(paste0("SNPlocs.Hsapiens.dbSNP", version, ".", build), ask=FALSE, update=FALSE)' "$DBSNP_VERSION" "$build" || exit 1; \
    done && \
    Rscript -e 'version <- commandArgs(trailingOnly=TRUE)[1]; builds <- strsplit(commandArgs(trailingOnly=TRUE)[2], " ")[[1]]; dbsnp <- paste0("SNPlocs.Hsapiens.dbSNP", version, ".", builds); required <- c("MungeSumstats", dbsnp, "BSgenome.Hsapiens.NCBI.GRCh38", "BSgenome.Hsapiens.1000genomes.hs37d5"); stopifnot(all(vapply(required, requireNamespace, logical(1), quietly=TRUE)))' "$DBSNP_VERSION" "$builds"
ENV PATH="$MAMBA_ROOT_PREFIX/bin:$PATH"
