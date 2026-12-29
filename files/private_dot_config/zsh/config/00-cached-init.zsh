# Starting a tool just to print its shell setup slows every new shell, so keep the output on disk.
zmodload -F zsh/stat b:zstat

# Source a command's output from a cache, rerunning the command only after a dependency changes.
# Usage: source_cached <name> <dependency> ... -- <command> [<argument> ...]
# A dependency is a command name or a file. Homebrew upgrades change the resolved path and apt
# upgrades change the modification time, so the cache key uses both.
# To clear the cache: rm -r $XDG_CACHE_HOME/zsh/init
function source_cached() {
  local cache_file="$XDG_CACHE_HOME/zsh/init/$1.zsh" cache_key='#' cached_key='' dependency output
  local -a modified
  shift

  while (( $# > 0 )) && [[ $1 != -- ]]; do
    dependency="${commands[$1]:-$1}"
    dependency="${dependency:A}"
    zstat -A modified +mtime -- "$dependency" 2>/dev/null || modified=(missing)
    cache_key+=" $dependency@$modified[1]"
    shift
  done
  shift

  [[ -r $cache_file ]] && IFS= read -r cached_key < "$cache_file"
  if [[ $cached_key != "$cache_key" ]]; then
    # Never cache a failure, so a broken or outdated tool is retried by the next shell.
    output="$("$@")" && [[ -n $output ]] || return 0
    # Rename into place so a shell starting at the same time cannot read half a file. If the
    # cache cannot be written, still set up this shell.
    if ! { mkdir -p "${cache_file:h}" &&
      print -r -- "$cache_key"$'\n'"$output" > "$cache_file.$$" &&
      mv -f "$cache_file.$$" "$cache_file" } 2>/dev/null; then
      eval "$output"
      return
    fi
  fi

  source "$cache_file"
}
