# Axels smart updater for rootless docker

Bash script to update your rootless docker installation.

👤 Author: Axel Hahn \
🧾 Source: https://github.com/axelhahn/bash-rootless-docker-updater \
📜 License: GNU GPL 3.0

## Installation

Get the updater script with git clone or download of the achive.
The location of the script can be anywhere.

## Usage

Just run the script `./update-rootless-docker.sh`

What happens:

* It downloads an eol check script (on the 1st run) - see <https://git-repo.iml.unibe.ch/iml-open-source/eol-check/>
* If version check detects an up to date version then it stops with a friendly message
* If a minor version update is available, it will stop rootless docker service and install the current version

```txt
./update-rootless-docker.sh


   =====|  AXELS SMART UPDATER FOR ROOTLESS DOCKER  v0.1  |=====


INFO: Downloading eol_check.sh...
✅ Docker Engine v28.4.0: You are up to date.
   OK, your version is maintained.

   Nothing to do :-)

```

If no rootless docker is installed, the script will ask you if you want to install it.
