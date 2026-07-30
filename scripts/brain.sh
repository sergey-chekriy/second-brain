#!/usr/bin/env bash
set -euo pipefail

die(){ printf 'error: %s\n' "$*" >&2; exit 1; }
need(){ command -v "$1" >/dev/null 2>&1 || die "missing required command: $1"; }
need_all(){ for cmd in "$@"; do need "$cmd"; done; }
require_text(){
  local name="$1"; shift
  [[ -n "${*//[[:space:]]/}" ]] || die "$name requires a non-empty argument"
}
next_path(){
  local target="$1" dir base name ext candidate n=2
  dir="$(dirname "$target")"
  base="$(basename "$target")"
  if [[ "$base" == *.* ]]; then
    name="${base%.*}"
    ext=".${base##*.}"
  else
    name="$base"
    ext=""
  fi
  candidate="$target"
  while [[ -e "$candidate" ]]; do
    candidate="$dir/$name-$n$ext"
    n=$((n + 1))
  done
  printf '%s\n' "$candidate"
}
process_inbox(){
  local src base target moved=0 skipped=0 failed=0
  mkdir -p raw/inbox/processed
  while IFS= read -r -d '' src; do
    base="$(basename "$src")"
    case "$base" in .gitkeep|.DS_Store) skipped=$((skipped + 1)); continue;; esac
    target="$(next_path "raw/inbox/processed/$base")"
    if mv "$src" "$target"; then moved=$((moved + 1)); else failed=$((failed + 1)); fi
  done < <(find raw/inbox -maxdepth 1 -type f -print0)
  printf 'Inbox normalization complete: moved=%d skipped=%d failed=%d\n' "$moved" "$skipped" "$failed"
  [[ "$failed" -gt 0 ]] && return 1 || return 0
}
count_processed_pdfs(){
  local n=0 pdf
  [[ -d raw/inbox/processed ]] || { printf '0'; return; }
  while IFS= read -r -d '' pdf; do n=$((n + 1)); done < <(find raw/inbox/processed -type f -iname '*.pdf' -print0)
  printf '%d' "$n"
}
extract_pdfs(){
  local mode="${1:-optional}" total pdf rel out dir tmp_text tmp_md created=0 skipped=0 failed=0
  total="$(count_processed_pdfs)"
  if [[ "$total" -eq 0 ]]; then
    printf 'PDF extraction complete: created=0 skipped=0 failed=0\n'
    return 0
  fi
  if ! command -v pdftotext >/dev/null 2>&1; then
    printf 'warning: pdftotext not found; install Poppler with: brew install poppler\n' >&2
    printf 'PDF extraction complete: created=0 skipped=0 failed=%d\n' "$total"
    [[ "$mode" == required ]] && return 1 || return 0
  fi
  while IFS= read -r -d '' pdf; do
    rel="${pdf#raw/}"
    out="raw/extracted/${rel}.md"
    if [[ -f "$out" && "$out" -nt "$pdf" ]]; then
      skipped=$((skipped + 1))
      continue
    fi
    dir="$(dirname "$out")"
    tmp_text="${out}.text.$$"
    tmp_md="${out}.tmp.$$"
    mkdir -p "$dir"
    if pdftotext -layout "$pdf" "$tmp_text"; then
      {
        printf -- '---\n'
        printf 'type: extracted_pdf_text\n'
        printf 'source_file: %s\n' "$pdf"
        printf 'extractor: pdftotext\n'
        printf 'extractor_options: "-layout"\n'
        printf 'derived: true\n'
        printf -- '---\n\n'
        printf '# Extracted text: %s\n\n' "$(basename "$pdf")"
        cat "$tmp_text"
      } > "$tmp_md"
      mv "$tmp_md" "$out"
      rm -f "$tmp_text"
      created=$((created + 1))
    else
      rm -f "$tmp_text" "$tmp_md"
      printf 'warning: failed to extract PDF: %s\n' "$pdf" >&2
      failed=$((failed + 1))
    fi
  done < <(find raw/inbox/processed -type f -iname '*.pdf' -print0)
  printf 'PDF extraction complete: created=%d skipped=%d failed=%d\n' "$created" "$skipped" "$failed"
  [[ "$mode" == required && "$failed" -gt 0 ]] && return 1 || return 0
}
cd_repo_root(){
  if [[ -f package.json && -d raw && -d wiki && -d .agents ]]; then return; fi
  need git
  local root
  root="$(git rev-parse --show-toplevel 2>/dev/null)" || die "run from inside the repository"
  cd "$root"
  [[ -f package.json && -d raw && -d wiki && -d .agents ]] || die "not the second-brain repo root: $root"
}
usage(){
  cat <<'EOF'
Usage: ./scripts/brain.sh <command> [argument]

Commands:
  help                  Show this help.
  process-inbox         Move direct raw/inbox files into raw/inbox/processed/.
  extract-pdfs          Extract markdown wrappers from PDFs under raw/inbox/processed/.
  prepare-ingest        Process inbox, extract PDFs, and refresh manifest without Codex.
  manifest              Refresh .brain/manifest.json from raw/.
  ingest                Run writer pass, checks, status, and diff stat.
  verify                Run read-only reviewer pass, then diff stat.
  fix-review            Run fixer pass after explicit review findings.
  remove-source [--dry-run] "source" Remove source outputs/references, preserving raw.
  query "question"      Answer a question from wiki first, raw second.
  synthesize "task"     Create source-backed synthesis for a task.
  check                 Run repository checks.
  status                Show git status --short.
  diff                  Show concise generated-file diff.
  commit "message"      Check, add expected paths, and commit.
EOF
}

cd_repo_root
cmd="${1:-help}"
[[ $# -gt 0 ]] && shift

case "$cmd" in
  help|-h|--help)
    usage
    ;;
  process-inbox)
    process_inbox
    ;;
  extract-pdfs)
    extract_pdfs required
    ;;
  prepare-ingest)
    need npm
    process_inbox
    extract_pdfs required
    npm run manifest
    ;;
  manifest)
    need npm
    npm run manifest
    ;;
  ingest)
    need_all npm codex git
    process_inbox
    extract_pdfs optional
    npm run manifest
    codex 'Use $wiki-ingest. Ingest new raw files. Update wiki, index, log, and manifest. Do not edit raw sources.'
    npm run check
    git status --short
    git diff --stat
    ;;
  verify)
    need_all codex git
    codex 'Use $wiki-verify. Review the current git diff. Check generated wiki pages against raw sources. Find hallucinations, missing sources, duplicate pages, raw source modifications, broken structure, and risky claims. Do not edit files. Produce a concise review report.'
    git diff --stat
    ;;
  fix-review)
    need_all codex npm git
    codex 'Use $wiki-fix-review. Fix the reviewer findings in the generated knowledge base. Do not edit raw sources. Update index and log if needed. Run checks and summarize changes.'
    npm run check
    git status --short
    git diff --stat
    ;;
  remove-source)
    require_text remove-source "$@"
    need_all npm git
    npm run remove-source -- "$@"
    case " $* " in
      *" --dry-run "*) ;;
      *)
        npm run manifest
        npm run check
        git status --short
        git diff --stat
        ;;
    esac
    ;;
  query)
    require_text query "$@"
    need codex
    codex "Use \$wiki-query. Answer this question across the whole second-brain knowledge base unless it names a source scope. Use wiki first and raw/extracted sources as needed. Include Sources used and mention uncertainty: $*"
    ;;
  synthesize)
    require_text synthesize "$@"
    need codex
    codex "Use \$wiki-synthesis. Create a source-backed synthesis for this task. Use wiki first and raw sources second. Cite source files and mention uncertainty: $*"
    ;;
  check)
    need npm
    npm run check
    ;;
  status)
    need git
    git status --short
    ;;
  diff)
    need git
    git diff --stat
    git diff -- wiki/ docs/ .agents/ scripts/ tools/ package.json README.md AGENTS.md
    ;;
  commit)
    require_text commit "$@"
    need_all npm git
    npm run check
    git status --short
    printf '%s\n' 'raw/ is intentionally not auto-added. Add public raw files or raw/extracted text manually if desired.'
    git add AGENTS.md README.md package.json .gitignore .brain docs tools scripts .agents wiki outputs
    git commit -m "$*"
    ;;
  *)
    die "unknown command: $cmd (try: ./scripts/brain.sh help)"
    ;;
esac
