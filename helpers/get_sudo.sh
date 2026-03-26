#!/usr/bin/env bash
get_sudo() {
  # Check if we are running as sudo
  command -v sudo >/dev/null 2>&1 || return 1
  # The following command has 2 parts:
  #
  # 1. Run `sudo` with `-v`. Does the following:
  #    • with privilege: asks for a password immediately.
  #    • without privilege: exits with error code 1 and prints the message:
  #      Sorry, user <username> may not run sudo on <hostname>
  #
  # 2. Check for the words "may not run sudo" in the output to really tell
  #    whether the user has privileges or not. For that we have to make sure
  #    to run `sudo` in the default locale (with `LANG=`) so that the message
  #    stays consistent regardless of the user's locale.
  #
  ! LANG= sudo -v 2>&1 | grep -q "may not run sudo"
  if [ $? -eq 0 ]; then
    echo "User is sudo, continuing..."
  else
    echo "User may not sudo, aborting."
  fi
}
