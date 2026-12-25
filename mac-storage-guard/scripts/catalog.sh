# Shared by scan.sh and clean.sh. The ONLY places this plugin knows about.
# Format: id|label|path under your home folder|note
# Labels: safe (rebuilds itself), check (costly to get back), leave (never deleted).
catalog() {
  cat <<'LIST'
npm-cache|safe|.npm/_cacache|npm downloads again when needed
pip-cache|safe|Library/Caches/pip|Python downloads again when needed
brew-cache|safe|Library/Caches/Homebrew|Homebrew downloads again when needed
yarn-cache|safe|Library/Caches/Yarn|Yarn downloads again when needed
xcode-build|safe|Library/Developer/Xcode/DerivedData|Xcode rebuilds this
app-caches|check|Library/Caches|includes the cache rows above
ollama-models|check|.ollama/models|AI models you would have to download again
huggingface-models|check|.cache/huggingface|AI models you would have to download again
ios-backups|leave|Library/Application Support/MobileSync/Backup|iPhone and iPad backups
claude-history|leave|.claude/projects|your Claude chat history
downloads|leave|Downloads|your own files
LIST
}

require_home() {
  if [ -z "$HOME" ] || [ ! -d "$HOME" ] || [ "$(cd "$HOME" && pwd -P)" = "/" ]; then
    echo "Stopped: your home folder setting (HOME) looks wrong." >&2
    exit 2
  fi
}
