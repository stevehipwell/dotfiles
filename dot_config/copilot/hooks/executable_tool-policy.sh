#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

if [[ -z "${COPILOT_HOME:-}" ]]; then
  exit 1
fi

config_file="${COPILOT_HOME%/}/tool-policy.json"

SEGMENTS=()
WORDS=()

emit() {
  local decision="${1}"
  local reason="${2}"

  jq -nc \
    --arg decision "${decision}" \
    --arg reason "${reason}" \
    '{permissionDecision: $decision, permissionDecisionReason: $reason}'
  exit 0
}

validate_syntax() {
  local src="${1}"
  local len="${#src}"
  local i=0
  local quote=""
  local ch=""

  while ((i < len)); do
    ch="${src:i:1}"

    if [[ -n "${quote}" ]]; then
      if [[ "${ch}" == "${quote}" ]]; then
        quote=""
      elif [[ "${quote}" == '"' ]]; then
        case "${ch}" in
          '\')
            if ((i + 1 < len)); then
              i=$((i + 1))
            else
              emit "ask" "Trailing escape requires approval"
            fi
            ;;
          '$' | '`')
            emit "ask" "Double-quoted shell expansion requires approval"
            ;;
          *)
            ;;
        esac
      fi
    else
      case "${ch}" in
        "'" | '"')
          quote="${ch}"
          ;;
        '\')
          if ((i + 1 < len)); then
            i=$((i + 1))
          else
            emit "ask" "Trailing escape requires approval"
          fi
          ;;
        '$' | '`' | '{' | '}' | '<' | '>' | '(' | ')')
          emit "ask" "Shell expansion, subshell, or redirection requires approval"
          ;;
        *)
          ;;
      esac
    fi

    i=$((i + 1))
  done

  if [[ -n "${quote}" ]]; then
    emit "ask" "Unclosed quote requires approval"
  fi
}

split_segments() {
  local src="${1}"
  local len="${#src}"
  local i=0
  local quote=""
  local seg=""
  local ch=""
  local next=""

  SEGMENTS=()

  while ((i < len)); do
    ch="${src:i:1}"
    next=""
    if ((i + 1 < len)); then
      next="${src:i+1:1}"
    fi

    if [[ -n "${quote}" ]]; then
      seg+="${ch}"
      if [[ "${ch}" == "${quote}" ]]; then
        quote=""
      elif [[ "${quote}" == '"' && "${ch}" == '\' ]] && ((i + 1 < len)); then
        seg+="${next}"
        i=$((i + 1))
      fi
    else
      case "${ch}" in
        "'" | '"')
          quote="${ch}"
          seg+="${ch}"
          ;;
        '\')
          if ((i + 1 < len)); then
            seg+="${ch}${next}"
            i=$((i + 1))
          else
            emit "ask" "Trailing escape requires approval"
          fi
          ;;
        ';' | '|')
          SEGMENTS+=("${seg}")
          if [[ "${ch}" == '|' && "${next}" == '|' ]]; then
            i=$((i + 1))
          fi
          seg=""
          ;;
        '&')
          if [[ "${next}" == '&' ]]; then
            SEGMENTS+=("${seg}")
            i=$((i + 1))
            seg=""
          else
            emit "ask" "Background operator requires approval"
          fi
          ;;
        *)
          seg+="${ch}"
          ;;
      esac
    fi

    i=$((i + 1))
  done

  SEGMENTS+=("${seg}")
}

tokenize_segment() {
  local src="${1}"
  local len="${#src}"
  local i=0
  local quote=""
  local tok=""
  local has_tok=0
  local ch=""

  WORDS=()

  while ((i < len)); do
    ch="${src:i:1}"

    if [[ -n "${quote}" ]]; then
      if [[ "${ch}" == "${quote}" ]]; then
        quote=""
        has_tok=1
      elif [[ "${quote}" == '"' && "${ch}" == '\' ]] && ((i + 1 < len)); then
        i=$((i + 1))
        tok+="${src:i:1}"
        has_tok=1
      else
        tok+="${ch}"
        has_tok=1
      fi
    else
      case "${ch}" in
        "'" | '"')
          quote="${ch}"
          has_tok=1
          ;;
        '\')
          if ((i + 1 < len)); then
            i=$((i + 1))
            tok+="${src:i:1}"
            has_tok=1
          else
            emit "ask" "Trailing escape requires approval"
          fi
          ;;
        [[:space:]])
          if ((has_tok == 1)); then
            WORDS+=("${tok}")
            tok=""
            has_tok=0
          fi
          ;;
        *)
          tok+="${ch}"
          has_tok=1
          ;;
      esac
    fi

    i=$((i + 1))
  done

  if [[ -n "${quote}" ]]; then
    emit "ask" "Unclosed quote requires approval"
  fi

  if ((has_tok == 1)); then
    WORDS+=("${tok}")
  fi
}

check_segment() {
  local seg="${1}"
  local trimmed="${seg}"
  local word_count=0
  local idx=0
  local bin=""
  local any_args=""
  local subcmd=""
  local j=0

  trimmed="${trimmed#"${trimmed%%[![:space:]]*}"}"
  trimmed="${trimmed%"${trimmed##*[![:space:]]}"}"

  if [[ -z "${trimmed}" ]]; then
    emit "ask" "Empty command segment requires approval"
  fi

  tokenize_segment "${trimmed}"
  word_count="${#WORDS[@]}"

  if ((word_count == 0)); then
    emit "ask" "Empty command segment requires approval"
  fi

  while ((idx < word_count)) && [[ "${WORDS[idx]}" =~ ^[A-Za-z_][A-Za-z0-9_]*= ]]; do
    idx=$((idx + 1))
  done

  if ((idx >= word_count)); then
    emit "ask" "Assignment-only segment requires approval: ${trimmed}"
  fi

  bin="${WORDS[idx]}"
  any_args="$(jq -r --arg bin "${bin}" '.allowCommands[$bin].anyArgs // false' "${config_file}")"

  if [[ "${any_args}" == "true" ]]; then
    return 0
  fi

  j=$((idx + 1))
  while ((j < word_count)); do
    if [[ "${WORDS[j]}" == "--" ]]; then
      break
    fi
    if [[ "${WORDS[j]}" != -* ]]; then
      subcmd="${WORDS[j]}"
      break
    fi
    j=$((j + 1))
  done

  if [[ -z "${subcmd}" ]]; then
    emit "ask" "Command not in allowlist: ${trimmed}"
  fi

  if ! jq -e --arg bin "${bin}" --arg subcmd "${subcmd}" '
    (.allowCommands[$bin].subcommands // []) | index($subcmd) != null
  ' "${config_file}" > /dev/null; then
    emit "ask" "Command not in allowlist: ${trimmed}"
  fi
}

if [[ ! -r "${config_file}" ]]; then
  exit 1
fi

jq -e 'type == "object"' "${config_file}" > /dev/null

payload="$(cat)"
tool_name="$(jq -er '.toolName // .tool_name // empty' <<< "${payload}")"

if jq -e --arg tool "${tool_name}" '(.allowTools // []) | index($tool) != null' "${config_file}" > /dev/null; then
  emit "allow" "Tool allowed by policy: ${tool_name}"
fi

case "${tool_name}" in
  bash | shell | powershell)
    ;;
  *)
    emit "ask" "Approval required for tool: ${tool_name}"
    ;;
esac

cmd="$(jq -r '
  (.toolArgs // .tool_input // {}) as $args
  | if ($args | type) == "string" then
      ($args | fromjson? | .command // "")
    else
      ($args.command // "")
    end
' <<< "${payload}")"

if [[ -z "${cmd//[[:space:]]/}" ]]; then
  emit "ask" "Empty command requires approval"
fi

if [[ "${cmd}" == *$'\n'* || "${cmd}" == *$'\r'* ]]; then
  emit "ask" "Multiline commands require approval"
fi

validate_syntax "${cmd}"
split_segments "${cmd}"

for seg in "${SEGMENTS[@]}"; do
  check_segment "${seg}"
done

emit "allow" "Command matched allowlist"
