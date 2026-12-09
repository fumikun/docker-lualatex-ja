FROM ubuntu:26.04

LABEL org.opencontainers.image.title="lualatex-ja" \
      org.opencontainers.image.description="Japanese LuaLaTeX build environment (ltjsreport, luatexja-preset, biber, latexmk)" \
      org.opencontainers.image.source="https://github.com/fumikun/docker-lualatex-ja"

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        biber \
        ca-certificates \
        curl \
        fontconfig \
        fonts-ipaexfont-gothic \
        fonts-ipaexfont-mincho \
        fonts-noto-cjk \
        latexmk \
        texlive-bibtex-extra \
        texlive-fonts-recommended \
        texlive-lang-japanese \
        texlive-latex-extra \
        texlive-latex-recommended \
        texlive-luatex \
        texlive-pictures \
        texlive-science \
    && rm -rf /var/lib/apt/lists/* \
    && install -d -m 1777 /tmp/texmf-cache

# Harano Aji fonts are not packaged for Ubuntu; fetch pinned OTF files from upstream.
ARG HARANO_AJI_REF=f0f692c1e39593751a4796082fa5232185d91ecd
RUN set -eux; \
    dir=/usr/local/share/fonts/haranoaji; \
    install -d "$dir"; \
    base="https://raw.githubusercontent.com/trueroad/HaranoAjiFonts/${HARANO_AJI_REF}"; \
    fetch() { curl -fsSL -o "$dir/$1" "$base/$1"; echo "$2  $dir/$1" | sha256sum -c -; }; \
    fetch HaranoAjiMincho-Regular.otf 66ef3270e68690612e8bf982acfad0e8b40212ce64661cce2bb6d3a98ac84717; \
    fetch HaranoAjiMincho-Bold.otf 6ca49317c76fa6e83bb3db4ce88c75deabe44ccefaa9f0e4a9f7f13b8de0a498; \
    fetch HaranoAjiGothic-Regular.otf fb846296a5af628d5eaa5ac28838723a099b421c9b4f0d871413d2ad41893518; \
    fetch HaranoAjiGothic-Bold.otf 0daf46b82128d54d1cc32ab07c4ef512feb9504c076ad78bbd554ef1be735182; \
    fc-cache -f "$dir"

ENV LANG=C.UTF-8 \
    HOME=/tmp \
    TEXMFVAR=/tmp/texmf-cache \
    TEXMFCACHE=/tmp/texmf-cache

WORKDIR /work

CMD ["latexmk"]
