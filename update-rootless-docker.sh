#!/bin/bash
# ======================================================================
#
# AXELS SMART UPDATE FOR ROOTLESS DOCKER
#
# THX to
# - https://github.com/moby/moby/issues/42301
# - https://git-repo.iml.unibe.ch/iml-open-source/eol-check
#
# ----------------------------------------------------------------------
# 2025-09-10  v0.1  <www.axel-hahn.de>  initial version
# 2026-03-04  v0.2  <www.axel-hahn.de>  add update of eol_check; add help; add force flag; add modprobe ip_tables; show state after install
# ======================================================================

_VERSION="0.2"
FLAG_FORCE=0

self=$(basename "$0")
USAGE="This script updates your docker rootless installation.

   👤 Author: Axel Hahn
   🧾 Source: https://github.com/axelhahn/bash-rootless-docker-updater
   📜 License: GNU GPL 3.0


👉 SYNTAX: 
       $self [OPTIONS]

🔹 OPTIONS:
       -f|--force   force update; reinstall current version
       -h|--help    show this help and exit
"

# ----------------------------------------------------------------------
# MAIN
# ----------------------------------------------------------------------

echo "

-----=====#####|  AXELS SMART UPDATER FOR ROOTLESS DOCKER  v${_VERSION}  |#####=====------

"
cd "$( dirname "$0")" || exit 1

# parse params
while [[ "$#" -gt 0 ]]; do case $1 in
    -f|--force) FLAG_FORCE=1;shift;;
    -h|--help) echo "$USAGE"; exit 0;;
    *) if grep "^-" <<< "$1" >/dev/null ; then
           echo "ERROR: Unknown parameter: $1"; echo "Use -h for --help to see valid options"; echo; exit 2
       fi
       break;
       ;;
esac; done

# ----------| Install EOL check

if  find . -mtime +7 -name eol_check.sh | grep .; then
    echo "INFO: Removing old eol_check.sh..."
    mv -f eol_check.sh eol_check.sh.bak
fi

if [ ! -f eol_check.sh ]; then
    echo "INFO: Downloading eol_check.sh..."
    curl -s -o eol_check.sh https://git-repo.iml.unibe.ch/iml-open-source/eol-check/-/raw/master/eol_check.sh || (
        echo "ERROR: Download of eol_check.sh failed - try to resore eol_check.sh.bak..."
        if ! mv -f eol_check.sh.bak eol_check.sh; then
            echo "ERROR: Restore of eol_check.sh.bak failed."
        fi
    )
    echo
fi

test -f eol_check.sh || exit 2
chmod +x eol_check.sh

# ----------| EOL check

if [ -f ~/bin/dockerd ]; then
    ./eol_check.sh docker-engine 
    rc=$?
    echo
    if [ $rc -eq 0 ]; then
        echo "   Nothing to do :-)"
        echo
        if [ $FLAG_FORCE -eq 1 ]; then
            echo "INFO: Forcing reinstall"
        else
            exit 0
        fi
    fi
fi

# ----------| Detect existing rootless docker

if [ -f ~/bin/dockerd ]; then
    echo "INFO: Updating rootless docker ..."
    echo "      > Stopping docker service ..."
    systemctl --user stop docker
    echo "      > Removing file ~/bin/dockerd ..."
    rm -f ~/bin/dockerd
    echo
else
    echo "Rootless docker doesn't seem to be installed under user '$USER' ..."
    read -p "Install? [y/N] " -n 1 -r answer
    echo
    if [[ ! $answer =~ ^[Yy]$ ]]; then
        echo "Doing nothing. Bye."
        exit 3
    fi
fi

# ----------| Install

echo "INFO: set modprobe ip_tables"
sudo modprobe ip_tables

echo "INFO: Installing rootless docker..."
curl -fsSL https://get.docker.com/rootless | sh

# ----------| Show current version

echo
echo "✨ DONE!"
echo
echo INFO: current version and service state:
docker --version
systemctl --user status docker | grep Active | sed 's/^ *//g'
echo

# ----------------------------------------------------------------------
