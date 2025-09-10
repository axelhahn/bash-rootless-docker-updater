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
# ======================================================================

_VERSION="0.1"

# ----------------------------------------------------------------------
# MAIN
# ----------------------------------------------------------------------

echo "

   =====|  AXELS SMART UPDATER FOR ROOTLESS DOCKER  v${_VERSION}  |=====

"
cd "$( dirname "$0")" || exit 1

# ----------| Install EOL check

if [ ! -f eol_check.sh ]; then
    echo "INFO: Downloading eol_check.sh..."
    curl -s -o eol_check.sh https://git-repo.iml.unibe.ch/iml-open-source/eol-check/-/raw/master/eol_check.sh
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
        exit 0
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

echo "INFO: Installing rootless docker..."
curl -fsSL https://get.docker.com/rootless | sh

# ----------------------------------------------------------------------
