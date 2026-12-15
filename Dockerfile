FROM ubuntu:24.04

RUN apt-get update \
    && apt-get install -y --no-install-recommends bash coreutils findutils gawk python3 shellcheck \
    && rm -rf /var/lib/apt/lists/*

# UTF-8, żeby awk liczył długość polskich nazw w znakach, a nie w bajtach
ENV LANG=C.UTF-8

# Obraz ubuntu:24.04 ma już zwykłego użytkownika "ubuntu" (UID 1000).
# Pracujemy jako on, bo root ignoruje prawa dostępu (np. test -w zawsze prawdziwy).
USER ubuntu
WORKDIR /work
CMD ["bash"]
