#!/usr/bin/env bash
# Create a symbolic link and overwrite if necessary
force_link() {
  local src="$1"
  local dest="$HOME/$(basename $src)"

  # use destination variable instead if it's passed
  if [ ! -z "$2" ]; then
    dest="$2"
  fi

  # If target is a directory
  if [ -d $src ]; then
    if [ "$(basename $src)" == ".ssh" ]; then
      link_ssh
    else
      sudo ln -sfn "$src" "$dest"
    fi
  # or if it is a regular file
  else
    sudo ln -sf "$src" "$dest"
  fi

  if [ $? -eq 0 ]; then
    echo -e "Symlink created for $(basename $src) \ninto $dest"
    echo
  else
    echo -e "Symlink for $(basename $src) \ninto $dest failed."
    echo
  fi
}
