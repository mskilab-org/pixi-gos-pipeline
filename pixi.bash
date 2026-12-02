set -a


# export PIXI_HOME=/gpfs/data/molecpathlab-research/Mskilab_Pipeline/pixi-gos-pipeline

git()  {
    local _cmd_local_JsFDXcXr candidate _prepended_path resolved
    for candidate in $( echo $( type -P git || echo _NOT_A_FILE_mzARlLGj ) ) /usr/bin/git /bin/git; do
		resolved=$(command -v -- "$candidate" 2>/dev/null)
		if [ -n "$resolved" ] && [ -f "$resolved" ] && [ -x "$resolved" ]; then
			_cmd_local_JsFDXcXr=${resolved}
            break
        fi
    done
	if { module avail git | grep "git" ; } > /dev/null 2>&1 && ! [ -n "$_cmd_local_JsFDXcXr" ]; then
		module load git
		_cmd_local_JsFDXcXr=$( echo $( type -P git || echo _NOT_A_FILE_mzARlLGj ) )
	fi
    if [ -n "$_cmd_local_JsFDXcXr" ]; then
		_prepended_path=$( dirname "$_cmd_local_JsFDXcXr" )
		PATH=${_prepended_path}:~/.local/bin:${PATH} command "$_cmd_local_JsFDXcXr" "$@"
    else
        echo "command 'git' not found" >&2
		return 1
    fi
}

if [ -z "${PIXI_HOME:-}" ]; then
	PIXI_HOME=~/.local/pixi-gos-pipeline
fi
export PIXI_HOME

if ! [ -d "${PIXI_HOME}" ]; then
	git clone --recurse-submodules https://github.com/mskilab-org/pixi-gos-pipeline.git "$PIXI_HOME" || return 1
fi


export XDG_CACHE_HOME=${PIXI_HOME}/.cache
export PIXI_CACHE_DIR=${XDG_CACHE_HOME}/rattler/cache

set -a

# Self-deploying pixi entrypoint
pixi() {
    
    export XDG_CACHE_HOME=${PIXI_HOME}/.cache
    export PIXI_CACHE_DIR=${XDG_CACHE_HOME}/rattler/cache
    local entrypoint="$PIXI_HOME/bin/pixi"

    if [ ! -f "$entrypoint" ]
    then
        echo "First-time pixi setup..."
        (set -o pipefail; curl -fsSL https://pixi.sh/install.sh | PIXI_NO_PATH_UPDATE=true sh) > /dev/null || return 1
    fi

    # ensure that workspace envs are stored in the pixi cache
    command "$entrypoint" config set detached-environments true || return 1
    command "$entrypoint" "$@"
}

if ! [[ "$PATH" =~ "$PIXI_HOME/bin" ]]; then
	export PATH=$PIXI_HOME/bin:${PATH}
fi
	

set +a
