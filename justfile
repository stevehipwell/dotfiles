set shell := ["bash", "-euo", "pipefail", "-c"]
set script-interpreter := ["bash", "-euo", "pipefail"]

sh_paths := if path_exists(".chezmoiscripts") == "true" { ". .chezmoiscripts" } else { "." }

default:
  just --list

# Run all formatting and lint checks (CI target)
check: fmt-check lint

# Format all static files in place
fmt: fmt-sh fmt-md fmt-yaml

# Verify static file formatting without modifying files
fmt-check: fmt-check-sh fmt-check-md fmt-check-yaml

# Run all static and template linters
lint: lint-sh lint-md lint-templates

# --- Shell ---

fmt-sh:
  shfmt -l -w {{sh_paths}}

fmt-check-sh:
  shfmt -d {{sh_paths}}

[script]
lint-sh:
  IFS=$'\n\t'

  readarray -t files < <(shfmt -f {{sh_paths}} | grep -Ev '(\.zsh|zshrc|zprofile)$' || true)
  if (( ${#files[@]} > 0 )); then
    shellcheck "${files[@]}"
  fi

# --- Markdown ---

fmt-md:
  rumdl fmt .

fmt-check-md:
  rumdl fmt --check .

lint-md:
  rumdl check .

# --- YAML ---

fmt-yaml:
  yamlfmt .

fmt-check-yaml:
  yamlfmt -lint .

# --- Templates ---

[script]
lint-templates:
  IFS=$'\n\t'

  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT

  readarray -d '' -t templates < <(find . -not -path './.git/*' -name '*.tmpl' -print0)
  if (( ${#templates[@]} == 0 )); then
    exit 0
  fi

  sh_files=()
  yaml_files=()
  md_files=()

  for tmpl in "${templates[@]}"; do
    rel="${tmpl#./}"
    out="$tmp_dir/${rel%.tmpl}"
    mkdir -p "$(dirname "$out")"

    chezmoi execute-template < "$tmpl" > "$out"

    case "$out" in
      *.sh|*.bash)
        sh_files+=("$out")
        ;;
      *.yaml|*.yml)
        yaml_files+=("$out")
        ;;
      *.md)
        md_files+=("$out")
        ;;
      *)
        read -r first_line < "$out" || true
        if [[ "$first_line" =~ ^#!.*(sh|bash) ]]; then
          sh_files+=("$out")
        fi
        ;;
    esac
  done

  if (( ${#sh_files[@]} > 0 )); then
    shfmt -d "${sh_files[@]}"
    shellcheck "${sh_files[@]}"
  fi

  if (( ${#yaml_files[@]} > 0 )); then
    yamlfmt -lint "${yaml_files[@]}"
  fi

  if (( ${#md_files[@]} > 0 )); then
    rumdl fmt --check "${md_files[@]}"
    rumdl check "${md_files[@]}"
  fi
