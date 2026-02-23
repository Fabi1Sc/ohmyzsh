# Custom Git prompt function with push status
git_prompt_my_candy() {
  local ref
  ref=$(command git symbolic-ref HEAD 2> /dev/null) || ref=$(command git rev-parse --short HEAD 2> /dev/null) || return
  
  # Check if there are commits to push
  local need_push=false
  if $(command git rev-parse --abbrev-ref @{upstream} >/dev/null 2>/dev/null); then
    local local_ref=$(command git rev-parse @ 2>/dev/null)
    local remote_ref=$(command git rev-parse @{upstream} 2>/dev/null)
    if [ "$local_ref" != "$remote_ref" ]; then
      need_push=true
    fi
  fi
  
  # Check for uncommitted changes (including untracked files)
  if $(command git diff --quiet 2> /dev/null) && $(command git diff --cached --quiet 2> /dev/null) && $(test -z "$(command git ls-files --others --exclude-standard 2> /dev/null)"); then
    # Clean state - green
    if [ "$need_push" = true ]; then
      echo "%{%}%F{green}%B[%{%}${ref#refs/heads/}%{%}%F{green}%B]%{%}%f%b [need push]"
    else
      echo "%{%}%F{green}%B[%{%}${ref#refs/heads/}%{%}%F{green}%B]%{%}%f%b"
    fi
  else
    # Dirty state - orange (no asterisk)
    if [ "$need_push" = true ]; then
      echo "%{%}%F{208}%B[%{%}${ref#refs/heads/}%{%}%F{208}%B]%{%}%f%b [need push]"
    else
      echo "%{%}%F{208}%B[%{%}${ref#refs/heads/}%{%}%F{208}%B]%{%}%f%b"
    fi
  fi
}

PROMPT=$'%{$fg_bold[green]%} %{$fg[blue]%}%D{[%X]} %{$reset_color%}%{$fg[white]%}[%~]%{$reset_color%} $(git_prompt_my_candy)
%{$fg[white]%}->%{$fg_bold[white]%} %#%{$reset_color%} '
