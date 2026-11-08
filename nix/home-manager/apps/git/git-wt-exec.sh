usage() {
  cat <<'EOF'
Usage: git wt-exec [-w <worktree-name>]... [--] <command> [args...]
       git-wt-exec [-w <worktree-name>]... [--] <command> [args...]

Run at the root of each worktree, including main.
Use -w to select by directory name.
Continue after failures; exit nonzero if any command fails.
EOF
}

names=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -w|--worktree)
      if [[ $# -lt 2 || -z "$2" ]]; then
        usage >&2
        exit 2
      fi
      names+=("$2")
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    -*)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
    *) break ;;
  esac
done

if [[ $# -eq 0 ]]; then
  usage >&2
  exit 2
fi

listing=$(mktemp)
trap 'rm -f "$listing"' EXIT
git worktree list --porcelain -z > "$listing"

paths=()
path=''
bare=false
while IFS= read -r -d '' field; do
  case "$field" in
    'worktree '*) path=${field#worktree } ;;
    bare) bare=true ;;
    '')
      if [[ "$bare" == false && -n "$path" ]]; then
        paths+=("$path")
      fi
      path=''
      bare=false
      ;;
  esac
done < "$listing"

selected=()
if [[ ${#names[@]} -eq 0 ]]; then
  selected=("${paths[@]}")
else
  for name in "${names[@]}"; do
    matches=0
    for path in "${paths[@]}"; do
      if [[ "${path##*/}" == "$name" ]]; then
        matches=$((matches + 1))
      fi
    done
    if [[ "$matches" -ne 1 ]]; then
      printf 'Worktree name must match exactly one directory: %s (%s matches)\n' "$name" "$matches" >&2
      exit 2
    fi
  done
  for path in "${paths[@]}"; do
    for name in "${names[@]}"; do
      if [[ "${path##*/}" == "$name" ]]; then
        selected+=("$path")
        break
      fi
    done
  done
fi

if [[ ${#selected[@]} -eq 0 ]]; then
  printf 'No worktrees to execute in.\n' >&2
  exit 1
fi

status=0
for path in "${selected[@]}"; do
  printf '==> %s\n' "$path" >&2
  if (cd -- "$path" && exec "$@"); then
    continue
  else
    code=$?
    printf 'Command failed in %s (exit %s)\n' "$path" "$code" >&2
    status=1
  fi
done
exit "$status"
