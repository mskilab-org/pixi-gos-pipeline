#!/usr/bin/env bash
set -e -o pipefail

if [ -f "${BASH_SOURCE[0]}" ] && [ -f "$(dirname -- "${BASH_SOURCE[0]}")/pixi.bash" ]; then
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
    bootstrap=$PWD/pixi.bash
else
    bootstrap_dir=$(mktemp -d)
    trap 'rm -rf -- "$bootstrap_dir"' EXIT
    bootstrap=$bootstrap_dir/pixi.bash
    curl -fsSL https://raw.githubusercontent.com/mskilab-org/pixi-gos-pipeline/main/pixi.bash -o "$bootstrap"
fi

ask_yes_no() {
    local answer
    while true; do
        printf '%s ' "$1"
        IFS= read -r answer || return 1
        case "$answer" in
            [Yy]|[Yy][Ee][Ss]) return 0 ;;
            [Nn]|[Nn][Oo]) return 1 ;;
            '') [ "$2" = yes ]; return ;;
            *) printf 'Please answer yes or no.\n' ;;
        esac
    done
}

printf 'PIXI_HOME directory [%s]: ' "$HOME/.local/pixi-gos-pipeline"
IFS= read -r install_home || exit 1
install_home=${install_home:-"$HOME/.local/pixi-gos-pipeline"}
case "$install_home" in
    '~') install_home=$HOME ;;
    '~/'*) install_home=$HOME/${install_home:2} ;;
esac
case "$install_home" in
    /*) ;;
    *) install_home=$PWD/$install_home ;;
esac
export PIXI_HOME=$install_home

if [ -e "$PIXI_HOME" ] && { [ ! -f "$PIXI_HOME/pixi.bash" ] || [ ! -f "$PIXI_HOME/pixi.bash.setup" ] || [ ! -f "$PIXI_HOME/pixi.toml" ]; }; then
    printf 'PIXI_HOME already exists but is not a pipeline checkout: %s\n' "$PIXI_HOME" >&2
    exit 1
fi

. "$bootstrap"
cd -- "$PIXI_HOME"
printf 'Using PIXI_HOME: %s\n' "$PIXI_HOME"
printf 'To activate Pixi in your current shell, run:\n  export PIXI_HOME=%q\n  . "$PIXI_HOME/pixi.bash"\n' "$PIXI_HOME"

if ! ask_yes_no 'Install the full environments and source-managed tools now? Downloads can be large. [Y/n]' yes; then
    printf 'Setup deferred. Run:\n  export PIXI_HOME=%q\n  cd -- "$PIXI_HOME"\n  bash ./pixi.bash.setup\n' "$PIXI_HOME"
    exit 0
fi

bash ./pixi.bash.setup
printf 'Full environment setup completed.\n'

if ask_yes_no 'Add the Pixi activation snippet to ~/.bashrc? [y/N]' no; then
    printf -v snippet 'export PIXI_HOME=%q; . "$PIXI_HOME/pixi.bash"' "$PIXI_HOME"
    if [ -f "$HOME/.bashrc" ] && grep -Fqx -- "$snippet" "$HOME/.bashrc"; then
        printf 'The activation snippet is already in ~/.bashrc.\n'
    else
        printf '\n# GOS pipeline Pixi activation\n%s\n' "$snippet" >> "$HOME/.bashrc"
        printf 'Added the activation snippet to ~/.bashrc.\n'
    fi
fi
