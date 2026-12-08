fpath=("$HOME/.docker/completions" $fpath)

# Regenerate completions when missing or older than the mise-installed binary.
for _cmd in docker colima; do
  _file="$HOME/.docker/completions/_$_cmd"
  if (( $+commands[$_cmd] )) && [[ ! -s $_file || $commands[$_cmd] -nt $_file ]]; then
    mkdir -p "${_file:h}" && $_cmd completion zsh >| "$_file"
  fi
done
unset _cmd _file
