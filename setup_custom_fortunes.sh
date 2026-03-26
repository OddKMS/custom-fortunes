#!/usr/bin/env bash
# Converts creates header files from the text files found in ./fortunes
# and symlinks both into the fortunes directory (/usr/share/games/fortune)

# Please forgive this chained-together mess
SCRIPT_HOME="$(realpath $(dirname $(git rev-parse --git-dir)))"

FORTUNES=$SCRIPT_HOME/fortunes
FORTUNES_DEST=/usr/share/games/fortunes

# Source helper functions
source <(cat $SCRIPT_HOME/helpers/*)

echo "****************************************"
echo "***  Custom fortunes auto-installer  ***"
echo "****************************************"
echo
echo "Requesting sudo privileges, please wait."
get_sudo
echo

if ! [[ -x "$(command -v fortune)" ]]; then
  echo "Fortune is not installed on this system."
  echo "Do you want to install Fortune now? (y/n)"
  echo
  echo "----------------------------------------"
  read -n 1 -s confirm
  if [[ $confirm == "y" ]]; then
    sudo apt install fortune-mod -y
    if [[ $? -ne 0 ]]; then
      echo "----------------------------------------"
      echo "Installation failed, aborting."
      exit 1
    else
      echo "----------------------------------------"
      echo "Fortune has been successfully installed."
      echo "Continuing with setup of custom fortunes!"
    fi
  else
    echo
    echo "Aborting the auto-installer."
    exit 1
  fi
fi

echo
echo "Creating header files for fortune text files..."
echo "----------------------------------------"
# ignore existing .dat files when listing fortunes
for fortune in $(ls -AI "*.dat" $FORTUNES); do
  sudo strfile "$FORTUNES/$fortune" "$FORTUNES/$(basename $fortune .txt).dat"
  echo "----------------------------------------"
done

echo
echo "Symlinking fortune files..."
echo
if [ ! -d "$FORTUNES_DEST" ]; then
  sudo mkdir "$FORTUNES_DEST"
fi

# removing file identifier for the text files as we symlink them
# (or else they will not be recognized by fortune)
for fortune in $(ls -A $FORTUNES); do
  force_link "$FORTUNES/$fortune" "$FORTUNES_DEST/$(basename $fortune .txt)"
done

echo
echo "****************************************"
echo "***    Custom fortunes installed!    ***"
echo "***      Thank you for playing!      ***"
echo "****************************************"
