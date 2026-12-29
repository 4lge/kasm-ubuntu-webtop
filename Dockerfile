FROM docker.io/kasmweb/ubuntu-noble-desktop:1.19.0-rolling-daily
USER root

ENV HOME /home/kasm-default-profile
ENV STARTUPDIR /dockerstartup
ENV INST_SCRIPTS $STARTUPDIR/install
ENV XDG_DATA_DIRS /usr/local/share:/usr/share:/var/lib/flatpak/exports/share
WORKDIR $HOME

######### Download-Konfiguration (Hosts & Pfade) ###########
ARG RSTUDIO_HOST="download1.rstudio.org"
ARG RSTUDIO_PATH="electron/jammy/amd64/rstudio-2026.12.1-304-amd64.deb"

ARG QUARTO_HOST="github.com"
ARG QUARTO_PATH="quarto-dev/quarto-cli/releases/download/v1.11.10/quarto-1.11.10-linux-amd64.deb"

ARG VIVALDI_SUB="downloads"
ARG VIVALDI_HOST="vivaldi.com"
ARG VIVALDI_PATH="stable/vivaldi-stable_8.3.4191.64-1_amd64.deb"

ARG SEAFILE_HOST="www.algepop.net"
ARG SEAFILE_PATH="users/alge/seafile-9.0.14-ubuntu24.04"
ARG SEAFILE_VER="9.0.14-1"

ARG BETTERBIRD_HOST="www.betterbird.eu"
ARG BETTERBIRD_PATH="downloads/getloc.php?os=linux&lang=en-US&version=release"
ARG BETTERBIRD_DESKTOP_HOST="www.algepop.net"
ARG BETTERBIRD_DESKTOP_PATH="users/alge"

ARG KICAD_SUB="downloads"
ARG KICAD_HOST="kicad.org"
ARG KICAD_PATH="kicad/linux/explore/stable/download/kicad-10.0.9-x86_64.AppImage.tar"

ARG CURA_HOST="github.com"
ARG CURA_PATH="Ultimaker/Cura/releases/download/5.14.1/UltiMaker-Cura-5.14.1-linux-X64.AppImage"

ARG FREECAD_HOST="github.com"
ARG FREECAD_PATH="FreeCAD/FreeCAD/releases/download/26.3/FreeCAD_26.3-Linux-x86_64.AppImage"

ARG HELIUM_HOST="github.com"
ARG HELIUM_PATH="imputnet/helium-linux/releases/download/0.23.4.1/helium-bin_0.23.4.1-1_amd64.deb"

######### Customize Container Here ###########

RUN touch $HOME/Desktop/hello.txt
RUN echo "y" | /usr/bin/unminimize || /bin true; perl -pi -e "s/Types: deb/Types: deb deb-src/" /etc/apt/sources.list.d/ubuntu.sources 
RUN apt-get update && apt-get dist-upgrade -y
RUN apt-get install -y build-essential dirmngr apt-transport-https ca-certificates \
  software-properties-common btop htop inxi neofetch inkscape octave less screen pspp emacs-gtk elpa-ess texlive-latex-extra auctex \
  preview-latex-style texlive-bibtex-extra texlive-formats-extra texlive-extra-utils texmaker  libwmf-bin \
  texlive-lang-german maxima-emacs maxima-share pspp flatpak libssl-dev libclang-dev cmake libxml2-dev libfontconfig1-dev autorandr \
  libharfbuzz-dev libfribidi-dev fonts-inconsolata g++ git make ocl-icd-libopencl1 ocl-icd-opencl-dev pocl-opencl-icd openjdk-25-jdk \
  mc gdb valgrind libfreetype6-dev libpng-dev libtiff5-dev libjpeg-dev libwebp-dev libcurl4-openssl-dev rsync vim-gtk3 golang sbcl bc \
  ncal remmina freerdp3-x11 remmina-plugin-exec remmina-plugin-python remmina-plugin-spice remmina-plugin-www  remmina-plugin-x2go \
  ssvnc libuv1-dev xournalpp golang-go neovim openscad-mcad meshlab geomview && apt clean
RUN apt-get install -y texlive-fonts-extra && apt clean
RUN apt-get install -y lxqt && apt-get clean

# TeXmacs
RUN wget -qO- --no-check-certificate https://ftp.texmacs.org/TeXmacs/tmftp/repos/apt/apt-texmacs.asc | gpg --dearmor | sudo tee /usr/share/keyrings/texmacs-keyring.gpg > /dev/null; \
  echo "deb [signed-by=/usr/share/keyrings/texmacs-keyring.gpg] http://ftp.texmacs.org/TeXmacs/tmftp/repos/apt/ $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/texmacs.list > /dev/null; \
  apt-get update ;\
  apt-get install -y texmacs && apt-get clean

# R CRAN
RUN KS_SUB="keyserver" && \
  CRAN_SUB="cloud" && \
  CRAN_PATH="bin/linux/ubuntu" && \
  gpg --keyserver "${KS_SUB}.ubuntu.com" --recv-key '95C0FAF38DB3CCAD0C080A7BDC78B2DDEABC47B7' && \
  gpg --armor --export '95C0FAF38DB3CCAD0C080A7BDC78B2DDEABC47B7' | gpg --dearmor | tee /usr/share/keyrings/cran.gpg > /dev/null && \
  echo "deb [signed-by=/usr/share/keyrings/cran.gpg] https://${CRAN_SUB}.r-project.org/${CRAN_PATH} noble-cran40/" > /etc/apt/sources.list.d/cran.list
RUN apt-get update && apt-get install -y r-base r-base-dev && apt-get clean

# RStudio
RUN FILE=${RSTUDIO_PATH##*/} && \
  wget "https://${RSTUDIO_HOST}/${RSTUDIO_PATH}" -O "$FILE" && \
  (dpkg -i "$FILE" || apt-get install -f -y) && \
  rm -f "$FILE" && \
  perl -pi -e "s%/usr/lib/rstudio/rstudio%/usr/lib/rstudio/rstudio --no-sandbox %" /usr/share/applications/rstudio.desktop
RUN R CMD javareconf || /bin/true

# Quarto
RUN FILE=${QUARTO_PATH##*/} && \
  wget "https://${QUARTO_HOST}/${QUARTO_PATH}" -O "$FILE" && \
  (dpkg -i "$FILE" || apt-get install -f -y) && \
  rm -f "$FILE"

# Vivaldi
RUN FILE=${VIVALDI_PATH##*/} && \
  wget "https://${VIVALDI_SUB}.${VIVALDI_HOST}/${VIVALDI_PATH}" -O "$FILE" && \
  (dpkg -i "$FILE" || apt-get install -f -y) && \
  rm -f "$FILE" && \
  perl -pi -e "s%vivaldi-stable%vivaldi-stable --no-sandbox %" /usr/share/applications/vivaldi-stable.desktop

# Seafile
RUN for i in libseafile0t64_${SEAFILE_VER}_amd64.deb seafile-cli_${SEAFILE_VER}_all.deb python3-seafile_${SEAFILE_VER}_all.deb \
         seafile-daemon_${SEAFILE_VER}_amd64.deb seafile-gui_${SEAFILE_VER}_amd64.deb; do \
  wget "https://${SEAFILE_HOST}/${SEAFILE_PATH}/$i"; \
done; \
dpkg -i *seafile*.deb || /bin/true; \
apt-get install -f -y; \
rm -f *.deb 

# OBS Studio
RUN add-apt-repository ppa:obsproject/obs-studio && apt-get update || /bin/true 
RUN apt install -y obs-studio && apt-get clean

# Betterbird
RUN wget "https://${BETTERBIRD_HOST}/${BETTERBIRD_PATH}" -O download.txt; \
  DL=$(cat download.txt); \
  DLFILE=${DL##*/}; \
  wget "$DL"; \
  tar xJvfp "$DLFILE"; \
  rm -f "$DLFILE" download.txt; \
  mv betterbird /opt; ln -sf /opt/betterbird/betterbird /usr/bin/betterbird; \
  wget "https://${BETTERBIRD_DESKTOP_HOST}/${BETTERBIRD_DESKTOP_PATH}/Betterbird%20Mail.desktop" -O "/usr/share/applications/Betterbird Mail.desktop"

# KiCad
RUN TARFILE=${KICAD_PATH##*/} && \
  APPIMAGE=${TARFILE%.tar} && \
  wget "https://${KICAD_SUB}.${KICAD_HOST}/${KICAD_PATH}" -O "$TARFILE" && \
  tar -xf "$TARFILE" && \
  rm -f "$TARFILE" && \
  chmod 755 "./$APPIMAGE" && \
  "./$APPIMAGE" --appimage-extract && \
  rm -f "./$APPIMAGE" && \
  mv squashfs-root /opt/kicad-appimage && \
  ln -sf /opt/kicad-appimage/AppRun /usr/bin/kicad && \
  ln -sf /opt/kicad-appimage/org.kicad.kicad.desktop /usr/share/applications/ && \
  perl -pi -e "s/AppRun - --single-instance /\/usr\/bin\/kicad/g" /usr/share/applications/org.kicad.kicad.desktop && \
  ln -sf /opt/kicad-appimage/kicad.png /usr/share/icons/hicolor/128x128/


# UltiMaker Cura
RUN FILE=${CURA_PATH##*/} && \
  wget "https://${CURA_HOST}/${CURA_PATH}" -O "$FILE" && \
  chmod 755 "./$FILE" && \
  "./$FILE" --appimage-extract && \
  rm -f "./$FILE" && \
  mv squashfs-root /opt/ultimaker-cura-appimage && \
  ln -sf /opt/ultimaker-cura-appimage/AppRun /usr/bin/cura && \
  ln -sf /opt/ultimaker-cura-appimage/com.ultimaker.cura.desktop /usr/share/applications/ && \
  perl -pi -e "s/UltiMaker-Cura/\/usr\/bin\/cura/g" /usr/share/applications/com.ultimaker.cura.desktop && \
  ln -sf /opt/ultimaker-cura-appimage/cura-icon.png /usr/share/icons/hicolor/128x128/

# FreeCAD
RUN FILE=${FREECAD_PATH##*/} && \
  wget "https://${FREECAD_HOST}/${FREECAD_PATH}" -O "$FILE" && \
  chmod 755 "./$FILE" && \
  "./$FILE" --appimage-extract && \
  rm -f "./$FILE" && \
  mv squashfs-root /opt/freecad-appimage && \
  ln -sf /opt/freecad-appimage/AppRun /usr/bin/freecad && \
  ln -sf /opt/freecad-appimage/org.freecad.FreeCAD.desktop /usr/share/applications/ && \
  perl -pi -e "s/AppRun - --single-instance /\/usr\/bin\/freecad/g" /usr/share/applications/org.freecad.FreeCAD.desktop && \
  ln -sf /opt/freecad-appimage/org.freecad.FreeCAD.svg /usr/share/icons/hicolor/128x128/

# Helium Browser
RUN FILE=${HELIUM_PATH##*/} && \
  wget "https://${HELIUM_HOST}/${HELIUM_PATH}" -O "$FILE" && \
  (dpkg -i "$FILE" || apt-get install -f -y) && \
  rm -f "$FILE" && \
  perl -pi -e "s%helium%helium --no-sandbox %" /usr/share/applications/helium.desktop 

# RUN flatpak remote-add --if-not-exists flathub https://flathub.org && flatpak update -y
# RUN flatpak install -y app/com.github.IsmaelMartinez.teams_for_linux

######### End Customizations ###########

RUN chown 1000:0 $HOME
RUN $STARTUPDIR/set_user_permission.sh $HOME

ENV HOME /home/kasm-user
WORKDIR $HOME
RUN mkdir -p $HOME && chown -R 1000:0 $HOME

USER 1000
