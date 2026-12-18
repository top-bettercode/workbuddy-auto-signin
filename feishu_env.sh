#!/bin/bash
# launchd 和 cron 不加载交互式 Zsh。只解析指定变量的字面值，不执行用户配置。
_feishu_read() {
  local name="$1" file="$2" line value=""
  [ -f "$file" ] && [ -r "$file" ] || return 1
  local pattern="^[[:space:]]*(export[[:space:]]+)?${name}=(.*)$"
  local literal="^(\"([^\"]*)\"|'([^']*)'|([^[:space:]]+))[[:space:]]*(#.*)?$"
  while IFS= read -r line || [ -n "$line" ]; do
    [[ $line =~ $pattern ]] || continue
    line="${BASH_REMATCH[2]}"
    if [[ $line =~ $literal ]]; then
      value="${BASH_REMATCH[2]:-}${BASH_REMATCH[3]:-}${BASH_REMATCH[4]:-}"
    fi
  done < "$file"
  [ -n "$value" ] || return 1
  printf '%s' "$value"
}

_feishu_value() {
  local name="$1" ref
  _feishu_read "$name" "$HOME/.config/zsh/work.zsh" && return
  _feishu_read "$name" "$HOME/.zshrc" && return
  if [ -r "$HOME/.zshrc" ]; then
    while IFS= read -r ref; do
      ref=$(printf '%s' "$ref" | sed -E "s/[\"']//g; s/[[:space:]]*#.*$//; s/[[:space:]]+$//")
      ref="${ref%% *}"
      ref="${ref//\$HOME/$HOME}"
      ref="${ref//\~/$HOME}"
      [ -f "$ref" ] || continue
      _feishu_read "$name" "$ref" && return
    done < <(grep -E "^[[:space:]]*(source|\.)[[:space:]]+" "$HOME/.zshrc" 2>/dev/null \
      | sed -E "s/^[[:space:]]*(source|\.)[[:space:]]+//")
  fi
  printf '%s' "${2:-}"
}

export FEISHU_SELF_APP_ID="${FEISHU_SELF_APP_ID:-$(_feishu_value FEISHU_SELF_APP_ID)}"
export FEISHU_SELF_APP_SECRET="${FEISHU_SELF_APP_SECRET:-$(_feishu_value FEISHU_SELF_APP_SECRET)}"
export FEISHU_NOTIFY_RECEIVE_ID="${FEISHU_NOTIFY_RECEIVE_ID:-$(_feishu_value FEISHU_NOTIFY_RECEIVE_ID)}"
export FEISHU_NOTIFY_RECEIVE_ID_TYPE="${FEISHU_NOTIFY_RECEIVE_ID_TYPE:-$(_feishu_value FEISHU_NOTIFY_RECEIVE_ID_TYPE user_id)}"
unset -f _feishu_read _feishu_value
