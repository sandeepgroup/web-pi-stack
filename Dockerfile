# Fixed Python 3.11 compatibility for NumPy <2.0
FROM continuumio/miniconda3:23.5.2-0

WORKDIR /app

# Install system dependencies including Open Babel
RUN apt-get update && \
    apt-get install -y openbabel libopenbabel-dev && \
    rm -rf /var/lib/apt/lists/*

# Update conda and install RDKit via conda with Python 3.11 compatibility
RUN conda update -n base -c defaults conda && \
    conda install -c conda-forge python=3.11 rdkit pandas "numpy<2.0" matplotlib scipy pillow -y && \
    conda clean -afy

# Install streamlit and additional dependencies via pip
RUN pip install --no-cache-dir streamlit>=1.28.0 py3Dmol>=2.0.0 ipython_genutils ipywidgets stmol>=0.0.9

# Copy application files
COPY main.py ./
COPY utils/ ./utils/
COPY pi-stack-optimizer/ ./pi-stack-optimizer/
COPY data/ ./data/
COPY .streamlit/ ./.streamlit/

# Copy requirements.txt and packages.txt for reference
COPY requirements.txt ./
COPY packages.txt ./

EXPOSE 8501

HEALTHCHECK CMD curl --fail http://localhost:8501/_stcore/health || exit 1

ENTRYPOINT ["streamlit", "run", "main.py", "--server.port=8501", "--server.address=0.0.0.0"]
