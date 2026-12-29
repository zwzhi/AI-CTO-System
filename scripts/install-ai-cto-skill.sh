#!/usr/bin/env bash
set -euo pipefail

TARGET_HOST="codex"
SKILL_ROOT=""
PLUGIN_ROOT=""
REMOVE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host)
      TARGET_HOST="${2:-}"
      shift 2
      ;;
    --skill-root)
      SKILL_ROOT="${2:-}"
      shift 2
      ;;
    --plugin-root)
      PLUGIN_ROOT="${2:-}"
      shift 2
      ;;
    --remove)
      REMOVE=1
      shift
      ;;
    -h|--help)
      cat <<'EOF'
Usage: install-ai-cto-skill.sh [--host codex|zcode|claude|cursor|workbuddy|doubao|antigravity|all] [--skill-root DIR] [--plugin-root DIR] [--remove]
EOF
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd -P "$SCRIPT_DIR/.." && pwd -P)"
SOURCE_DIR="$REPO_ROOT/skills/ai-cto-system"

if [[ ! -f "$SOURCE_DIR/SKILL.md" || ! -f "$SOURCE_DIR/agents/openai.yaml" ]]; then
  echo "Canonical skill source missing SKILL.md or agents/openai.yaml: $SOURCE_DIR" >&2
  exit 1
fi

if [[ "$TARGET_HOST" == "all" ]]; then
  if [[ -n "$SKILL_ROOT" || -n "$PLUGIN_ROOT" ]]; then
    echo "--host all cannot be combined with --skill-root or --plugin-root" >&2
    exit 1
  fi
  for h in antigravity codex zcode claude cursor workbuddy doubao; do
    echo "=== HOST: $h ==="
    if [[ "$REMOVE" -eq 1 ]]; then
      bash "$0" --host "$h" --remove
    else
      bash "$0" --host "$h"
    fi
  done
  exit 0
fi

if [[ "$TARGET_HOST" == "antigravity" && -z "$SKILL_ROOT" ]]; then
  if [[ -z "$PLUGIN_ROOT" ]]; then
    PLUGIN_ROOT="$HOME/.gemini/config/plugins/ai-cto-system"
  fi
  SKILLS_DIR="$PLUGIN_ROOT/skills"
  DEST="$SKILLS_DIR/ai-cto-system"
  MARKER="$PLUGIN_ROOT/.antigravity-source.json"

  if [[ "$REMOVE" -eq 1 ]]; then
    if [[ ! -e "$DEST" && ! -e "$PLUGIN_ROOT" ]]; then
      echo "NOT_INSTALLED"
      exit 0
    fi
    if [[ ! -f "$MARKER" ]] || ! grep -q "\"canonicalSkillSource\": \"$SOURCE_DIR\"" "$MARKER"; then
      echo "Refusing to remove unverified Antigravity plugin path: $PLUGIN_ROOT" >&2
      exit 1
    fi
    rm -rf "$DEST"
    rm -f "$PLUGIN_ROOT/plugin.json" "$PLUGIN_ROOT/README.md" "$MARKER" "$PLUGIN_ROOT/assets/logo.png" "$PLUGIN_ROOT/assets/logo.svg"
    rmdir "$PLUGIN_ROOT/assets" 2>/dev/null || true
    rmdir "$SKILLS_DIR" 2>/dev/null || true
    rmdir "$PLUGIN_ROOT" 2>/dev/null || true
    echo "REMOVED"
    echo "Source: $SOURCE_DIR"
    echo "PluginRoot: $PLUGIN_ROOT"
    exit 0
  fi

  if [[ -e "$DEST" ]]; then
    if [[ ! -f "$MARKER" ]] || ! grep -q "\"canonicalSkillSource\": \"$SOURCE_DIR\"" "$MARKER"; then
      echo "Refusing to replace conflicting Antigravity discovery path: $DEST" >&2
      exit 1
    fi
  fi

  PKG_VERSION="$(grep -o '"version":[[:space:]]*"[^"]*"' "$REPO_ROOT/package.json" | head -n 1 | cut -d'"' -f4)"
  mkdir -p "$DEST/agents"
  cat > "$PLUGIN_ROOT/plugin.json" <<EOF
{
  "name": "ai-cto-system",
  "displayName": "AI CTO System",
  "version": "$PKG_VERSION",
  "description": "Principal Architect & Quality Gatekeeper entry for Antigravity, Claude Code, Cursor, Codex, ZCode, WorkBuddy, and Doubao.",
  "logo": "assets/logo.png",
  "author": {
    "name": "AI CTO System"
  },
  "repository": "https://github.com/zwzhi/AI-CTO-System",
  "suggestedPrompts": [
    "我想做一个新项目，请先按 AI CTO System 做 Idea 分析，不要直接编码。",
    "请接管当前项目，先运行只读体检并补齐治理四件套，不要修改业务代码。",
    "继续当前项目，读取 PROJECT_STATE.md 与 PROJECT_MEMORY.md 并推进下一个已授权任务。"
  ]
}
EOF
  cat > "$PLUGIN_ROOT/README.md" <<'EOF'
# AI CTO System (Antigravity Thin Plugin)

This plugin is a thin discovery wrapper for the canonical `skills/ai-cto-system` gateway.
EOF
  cp "$SOURCE_DIR/SKILL.md" "$DEST/SKILL.md"
  cp "$SOURCE_DIR/agents/openai.yaml" "$DEST/agents/openai.yaml"
  if [[ -f "$REPO_ROOT/assets/logo.png" ]]; then
    mkdir -p "$PLUGIN_ROOT/assets"
    cp "$REPO_ROOT/assets/logo.png" "$PLUGIN_ROOT/assets/logo.png"
  fi
  cat > "$MARKER" <<EOF
{
  "canonicalRepositoryRoot": "$REPO_ROOT",
  "canonicalSkillSource": "$SOURCE_DIR",
  "version": "$PKG_VERSION"
}
EOF
  echo "INSTALLED"
  echo "Source: $SOURCE_DIR"
  echo "PluginRoot: $PLUGIN_ROOT"
  echo "Discovery: $DEST"
  exit 0
fi

if [[ -z "$SKILL_ROOT" ]]; then
  case "$TARGET_HOST" in
    codex)     SKILL_ROOT="$HOME/.codex/skills" ;;
    zcode)     SKILL_ROOT="$HOME/.zcode/skills" ;;
    claude)    SKILL_ROOT="$HOME/.claude/skills" ;;
    cursor)    SKILL_ROOT="$HOME/.cursor/skills" ;;
    workbuddy) SKILL_ROOT="${WORKBUDDY_HOME:-$HOME/.workbuddy}/skills" ;;
    doubao)    SKILL_ROOT="$HOME/Doubao/skills" ;;
    *)
      echo "Unsupported host: $TARGET_HOST" >&2
      exit 1
      ;;
  esac
fi

mkdir -p "$SKILL_ROOT"
[[ "$SKILL_ROOT" != "/" ]] && SKILL_ROOT="${SKILL_ROOT%/}"
DEST="$SKILL_ROOT/ai-cto-system"

if [[ "$TARGET_HOST" == "workbuddy" || "$TARGET_HOST" == "doubao" ]]; then
  MARKER="$DEST/.ai-cto-source.json"
  PKG_VERSION="$(grep -o '"version":[[:space:]]*"[^"]*"' "$REPO_ROOT/package.json" | head -n 1 | cut -d'"' -f4)"
  is_verified_dir() {
    [[ -d "$DEST" && ! -L "$DEST" && -f "$MARKER" ]] && grep -Fq "\"canonicalSkillSource\": \"$SOURCE_DIR\"" "$MARKER" || return 1
    [[ -z "$(cd "$DEST" && find . \( -type f -o -type l \) ! -path './SKILL.md' ! -path './agents/openai.yaml' ! -path './.ai-cto-source.json')" ]]
  }
  if [[ "$REMOVE" -eq 1 ]]; then
    [[ ! -L "$DEST" && ! -e "$DEST" ]] && { echo "NOT_INSTALLED"; exit 0; }
    if [[ -L "$DEST" ]]; then
      [[ "$(cd -P "$DEST" && pwd -P)" == "$SOURCE_DIR" ]] || { echo "Refusing to remove unverified path: $DEST" >&2; exit 1; }
      rm "$DEST"
    else
      is_verified_dir || { echo "Refusing to remove unverified path: $DEST" >&2; exit 1; }
      rm -f "$DEST/agents/openai.yaml" "$DEST/SKILL.md" "$MARKER"
      rmdir "$DEST/agents" "$DEST" 2>/dev/null || true
    fi
    printf 'REMOVED\nSource: %s\nDiscovery: %s\n' "$SOURCE_DIR" "$DEST"; exit 0
  fi
  WAS_VERIFIED=0
  if [[ -L "$DEST" ]]; then
    [[ "$(cd -P "$DEST" && pwd -P)" == "$SOURCE_DIR" ]] || { echo "Refusing to replace conflicting path: $DEST" >&2; exit 1; }
    rm "$DEST"
  elif [[ -e "$DEST" ]]; then
    is_verified_dir || { echo "Refusing to replace conflicting path: $DEST" >&2; exit 1; }
    WAS_VERIFIED=1
  fi
  STATUS="INSTALLED"
  if [[ "$WAS_VERIFIED" -eq 1 ]] && cmp -s "$SOURCE_DIR/SKILL.md" "$DEST/SKILL.md" && cmp -s "$SOURCE_DIR/agents/openai.yaml" "$DEST/agents/openai.yaml" && grep -Fq "\"version\": \"$PKG_VERSION\"" "$MARKER"; then
    STATUS="ALREADY_INSTALLED"
  fi
  mkdir -p "$DEST/agents"
  cp "$SOURCE_DIR/SKILL.md" "$DEST/SKILL.md"
  cp "$SOURCE_DIR/agents/openai.yaml" "$DEST/agents/openai.yaml"
  printf '{\n  "canonicalRepositoryRoot": "%s",\n  "canonicalSkillSource": "%s",\n  "targetHost": "%s",\n  "version": "%s"\n}\n' "$REPO_ROOT" "$SOURCE_DIR" "$TARGET_HOST" "$PKG_VERSION" > "$MARKER"
  printf '%s\nSource: %s\nDiscovery: %s\n' "$STATUS" "$SOURCE_DIR" "$DEST"; exit 0
fi

if [[ "$REMOVE" -eq 1 ]]; then
  if [[ ! -L "$DEST" && ! -e "$DEST" ]]; then
    echo "NOT_INSTALLED"
    exit 0
  fi
  if [[ ! -L "$DEST" ]]; then
    echo "Refusing to remove non-symlink discovery path: $DEST" >&2
    exit 1
  fi
  RESOLVED="$(cd -P "$DEST" && pwd -P)"
  if [[ "$RESOLVED" != "$SOURCE_DIR" ]]; then
    echo "Refusing to remove foreign symlink: $DEST -> $RESOLVED" >&2
    exit 1
  fi
  rm "$DEST"
  echo "REMOVED"
  echo "Source: $SOURCE_DIR"
  echo "Discovery: $DEST"
  exit 0
fi

if [[ -L "$DEST" ]]; then
  RESOLVED="$(cd -P "$DEST" && pwd -P)"
  if [[ "$RESOLVED" != "$SOURCE_DIR" ]]; then
    echo "Refusing to replace conflicting symlink: $DEST -> $RESOLVED" >&2
    exit 1
  fi
  echo "ALREADY_INSTALLED"
  echo "Source: $SOURCE_DIR"
  echo "Discovery: $DEST"
  exit 0
elif [[ -e "$DEST" ]]; then
  echo "Refusing to replace existing non-symlink directory/file: $DEST" >&2
  exit 1
fi

ln -s "$SOURCE_DIR" "$DEST"
echo "INSTALLED"
echo "Source: $SOURCE_DIR"
echo "Discovery: $DEST"
