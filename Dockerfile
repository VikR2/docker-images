FROM registry.access.redhat.com/ubi8/ubi:latest

# Install dependencies
RUN dnf install -y \
    gcc make zlib-devel bzip2 bzip2-devel \
    sqlite sqlite-devel \
    openssl-devel wget xz xz-devel \
    libffi-devel tar libaio glibc unzip \
    python2-devel libnsl2 && \
    dnf clean all

# Create the symlink expected by Oracle
RUN ln -s /usr/lib64/libnsl.so.2 /usr/lib64/libnsl.so.1

# === Build Python 2.7.18 ===
WORKDIR /usr/src
RUN wget https://www.python.org/ftp/python/2.7.18/Python-2.7.18.tgz && \
    tar xzf Python-2.7.18.tgz && \
    cd Python-2.7.18 && \
    ./configure --prefix=/opt/python2 && \
    make -j$(nproc) && make install

ENV PATH="/opt/python2/bin:$PATH"

# === Install pip ===
RUN wget https://bootstrap.pypa.io/pip/2.7/get-pip.py && \
    python2 get-pip.py

# === Install Oracle Instant Client RPMs ===
COPY oracle-instantclient12.2-basic-12.2.0.1.0-1.x86_64.rpm /tmp/
COPY oracle-instantclient12.2-sqlplus-12.2.0.1.0-1.x86_64.rpm /tmp/
RUN rpm -ivh /tmp/oracle-instantclient12.2-basic-*.rpm && \
    rpm -ivh /tmp/oracle-instantclient12.2-sqlplus-*.rpm && \
    rm -f /tmp/oracle-instantclient12.2-*.rpm

# === Set Oracle environment variables ===
ENV LD_LIBRARY_PATH=/usr/lib/oracle/12.2/client64/lib
ENV PATH=$PATH:/usr/lib/oracle/12.2/client64/bin

# === Install cx_Oracle from PyPI ===
RUN pip install cx_Oracle==7.3.0

# === Validate install ===
RUN python2 -c "import cx_Oracle; print('cx_Oracle version:', cx_Oracle.version)" && \
    sqlplus -v
