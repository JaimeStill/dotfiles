# shellcheck shell=bash
# PATH for every kind of session: sourced from ~/.profile and from the top of ~/.bashrc, ahead of
# Ubuntu's interactive-only guard, so `ssh host cmd` finds mise and its tools too.
case ":$PATH:" in
  *":$HOME/.local/share/mise/shims:"*) ;;
  *) export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH" ;;
esac
