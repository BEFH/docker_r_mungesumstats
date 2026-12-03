FROM mambaorg/micromamba:2.10.0
COPY --chown=micromamba:micromamba R.yaml /tmp/env.yaml
RUN micromamba install -y -n base -f /tmp/env.yaml && \
    micromamba clean --all --yes && \
    /opt/conda/bin/Rscript -e 'BiocManager::install(c("SNPlocs.Hsapiens.dbSNP155.GRCh38", "SNPlocs.Hsapiens.dbSNP155.GRCh37"), ask=FALSE, update=FALSE)' && \
    /opt/conda/bin/Rscript -e 'for (pkg in c("MungeSumstats", "SNPlocs.Hsapiens.dbSNP155.GRCh38", "BSgenome.Hsapiens.NCBI.GRCh38", "SNPlocs.Hsapiens.dbSNP155.GRCh37", "BSgenome.Hsapiens.1000genomes.hs37d5")) stopifnot(requireNamespace(pkg, quietly=TRUE))'
ENV PATH="$MAMBA_ROOT_PREFIX/bin:$PATH"
