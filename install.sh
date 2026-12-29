#!/usr/bin/env bash
#
# MD-Ticket Installer
# https://github.com/wate/MD-Ticket
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/wate/MD-Ticket/master/install.sh | bash
#   TICKET_DIR=.custom curl -fsSL https://raw.githubusercontent.com/wate/MD-Ticket/master/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/wate/MD-Ticket/master/install.sh | bash -s -- --dir=.custom

set -e

# デフォルト設定
REPO_URL="https://github.com/wate/MD-Ticket"
DEFAULT_BRANCH="master"
RAW_URL="https://raw.githubusercontent.com/wate/MD-Ticket/${DEFAULT_BRANCH}"
DEFAULT_DIR=".ticket"
TICKET_DIR=""
BRANCH=""
FORCE_INSTALL=false

# 色定義
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ログ関数
info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

# ヘルプ表示
show_help() {
    cat << EOF
MD-Ticket Installer

Usage:
  curl -fsSL ${RAW_URL}/install.sh | bash
  TICKET_DIR=.custom curl -fsSL ${RAW_URL}/install.sh | bash
  curl -fsSL ${RAW_URL}/install.sh | bash -s -- [OPTIONS]

Options:
  -d, --dir=DIR       インストール先ディレクトリ (デフォルト: .ticket)
  -b, --branch=BRANCH ダウンロード元ブランチ (デフォルト: master)
  -f, --force         インストール済みのファイルを上書き更新(既存チケットとconfig.ymlは保持)
  -h, --help          このヘルプを表示

Environment Variables:
  TICKET_DIR          インストール先ディレクトリ (--dirオプションで上書き可能)
  TICKET_BRANCH       ダウンロード元ブランチ (--branchオプションで上書き可能)

Examples:
  # デフォルトディレクトリにインストール
  curl -fsSL ${RAW_URL}/install.sh | bash

  # 環境変数でディレクトリ指定
  TICKET_DIR=.custom curl -fsSL ${RAW_URL}/install.sh | bash

  # オプションでディレクトリ指定
  curl -fsSL ${RAW_URL}/install.sh | bash -s -- --dir=.custom

  # developブランチからインストール
  curl -fsSL https://raw.githubusercontent.com/wate/MD-Ticket/master/install.sh | bash -s -- --branch=develop

  # インストール済みのファイルを最新版に上書き更新(既存チケットとconfig.ymlは保持)
  curl -fsSL ${RAW_URL}/install.sh | bash -s -- --force

EOF
    exit 0
}

# 引数解析
CUSTOM_DIR=""
CUSTOM_BRANCH=""
while [[ $# -gt 0 ]]; do
    case $1 in
        -d|--dir)
            CUSTOM_DIR="$2"
            shift 2
            ;;
        --dir=*)
            CUSTOM_DIR="${1#*=}"
            shift
            ;;
        -b|--branch)
            CUSTOM_BRANCH="$2"
            shift 2
            ;;
        --branch=*)
            CUSTOM_BRANCH="${1#*=}"
            shift
            ;;
        -f|--force)
            FORCE_INSTALL=true
            shift
            ;;
        -h|--help)
            show_help
            ;;
        *)
            error "Unknown option: $1\nUse --help for usage information."
            ;;
    esac
done

# 優先順位: コマンドライン引数 > 環境変数 > デフォルト値
if [[ -n "$CUSTOM_DIR" ]]; then
    TICKET_DIR="$CUSTOM_DIR"
elif [[ -n "$TICKET_DIR" ]]; then
    TICKET_DIR="$TICKET_DIR"
else
    TICKET_DIR="$DEFAULT_DIR"
fi

if [[ -n "$CUSTOM_BRANCH" ]]; then
    BRANCH="$CUSTOM_BRANCH"
elif [[ -n "$TICKET_BRANCH" ]]; then
    BRANCH="$TICKET_BRANCH"
else
    BRANCH="$DEFAULT_BRANCH"
fi

# ブランチ指定に応じてRAW_URLを更新
RAW_URL="https://raw.githubusercontent.com/wate/MD-Ticket/${BRANCH}"

# curlまたはwgetの検出
if command -v curl &> /dev/null; then
    DOWNLOAD_CMD="curl -fsSL"
elif command -v wget &> /dev/null; then
    DOWNLOAD_CMD="wget -qO-"
else
    error "curl or wget is required but not installed."
fi

# 既存ディレクトリチェック
if [ -d "$TICKET_DIR" ]; then
    if [ "$FORCE_INSTALL" = false ]; then
        error "Directory '$TICKET_DIR' already exists. Use --force to update existing installation."
    fi
    warn "Force mode: Updating existing installation in '$TICKET_DIR'"
    warn "Existing tickets and config.yml will be preserved, but templates and documentation will be overwritten."
fi

# インストール開始
info "Branch: ${BRANCH}"
if [ "$FORCE_INSTALL" = true ]; then
    info "Updating MD-Ticket in '$TICKET_DIR'..."
else
    info "Installing MD-Ticket to '$TICKET_DIR'..."
fi

# ディレクトリ構造作成
if [ "$FORCE_INSTALL" = false ]; then
    info "Creating directory structure..."
    mkdir -p "$TICKET_DIR"/{_guide,_guide/integrations,_template,_shared/adr,_shared/prd,_files,_archive/_files,bug,idea,request,task}

    # .gitkeep作成
    touch "$TICKET_DIR/_archive/.gitkeep"
    touch "$TICKET_DIR/_archive/_files/.gitkeep"
    touch "$TICKET_DIR/_files/.gitkeep"
    touch "$TICKET_DIR/_shared/.gitkeep"
    touch "$TICKET_DIR/_shared/adr/.gitkeep"
    touch "$TICKET_DIR/_shared/prd/.gitkeep"
    touch "$TICKET_DIR/bug/.gitkeep"
    touch "$TICKET_DIR/idea/.gitkeep"
    touch "$TICKET_DIR/request/.gitkeep"
    touch "$TICKET_DIR/task/.gitkeep"
else
    info "Ensuring directory structure..."
    mkdir -p "$TICKET_DIR"/{_guide,_guide/integrations,_template,_shared/adr,_shared/prd,_files,_archive/_files,bug,idea,request,task}
fi

# ファイルダウンロード
info "Downloading files..."

download_file() {
    local file=$1
    local target=$2
    info "  - $file"
    $DOWNLOAD_CMD "$RAW_URL/$file" > "$target" || error "Failed to download $file"
}

# メインファイル
download_file "README.md" "$TICKET_DIR/README.md"
download_file "USAGE.md" "$TICKET_DIR/USAGE.md"
download_file "AGENTS.md" "$TICKET_DIR/AGENTS.md"
download_file "LICENSE" "$TICKET_DIR/LICENSE"
download_file ".gitignore" "$TICKET_DIR/.gitignore"

# ガイドファイル
download_file "_guide/ticket-types.md" "$TICKET_DIR/_guide/ticket-types.md"
download_file "_guide/ticket-lifecycle.md" "$TICKET_DIR/_guide/ticket-lifecycle.md"
download_file "_guide/reference-files.md" "$TICKET_DIR/_guide/reference-files.md"
download_file "_guide/issue-tracker-integration.md" "$TICKET_DIR/_guide/issue-tracker-integration.md"
download_file "_guide/issue-tracker-integration.d2" "$TICKET_DIR/_guide/issue-tracker-integration.d2"
download_file "_guide/integrations/redmine.md" "$TICKET_DIR/_guide/integrations/redmine.md"
download_file "_guide/integrations/backlog.md" "$TICKET_DIR/_guide/integrations/backlog.md"
download_file "_guide/integrations/github.md" "$TICKET_DIR/_guide/integrations/github.md"

# テンプレートファイル
download_file "_template/bug.md" "$TICKET_DIR/_template/bug.md"
download_file "_template/idea.md" "$TICKET_DIR/_template/idea.md"
download_file "_template/request.md" "$TICKET_DIR/_template/request.md"
download_file "_template/task.md" "$TICKET_DIR/_template/task.md"
download_file "_template/adr.md" "$TICKET_DIR/_template/adr.md"
download_file "_template/prd.md" "$TICKET_DIR/_template/prd.md"

# 設定ファイル(オプション)
# 利用者が種別を変えている場合があるため、既存のファイルは上書きしない
if [ -f "$TICKET_DIR/config.yml" ]; then
    info "Keeping existing config.yml"
else
    info "Downloading optional config file..."
    $DOWNLOAD_CMD "$RAW_URL/config.yml" > "$TICKET_DIR/config.yml" 2>/dev/null || warn "config.yml not found (optional)"
fi

if [ "$FORCE_INSTALL" = true ]; then
    success "MD-Ticket has been updated in '$TICKET_DIR'!"
    info "Templates and documentation have been updated to the latest version."
    info "Your existing tickets and config.yml have been preserved."
else
    success "MD-Ticket has been installed to '$TICKET_DIR'!"
fi

# AGENTS.md統合提案
if [ -f "AGENTS.md" ]; then
    echo ""
    warn "AGENTS.md found in current directory."
    info "To enable AI agent integration, add the following section to your AGENTS.md:"
    echo ""
    cat << 'EOF'
チケット管理
-------------------------

Markdownベースの軽量チケット管理(MD-Ticket)を使用しています。
チケットの作成・管理は`.ticket/`配下で行います。

詳細なルールとテンプレートは[チケット管理ガイド](.ticket/AGENTS.md)を参照してください。
EOF
    echo ""
fi

# 次のステップ
echo ""
info "Next steps:"
echo "  1. Read the documentation: ${TICKET_DIR}/README.md"
echo "  2. Create your first ticket: cp ${TICKET_DIR}/_template/task.md ${TICKET_DIR}/task/my-first-task.md"
echo "  3. (Optional) Add ticket management section to your AGENTS.md"
echo ""
info "Documentation: $REPO_URL"
