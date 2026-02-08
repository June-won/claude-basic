#!/bin/bash
set -e

# =============================================
# Claude Code All-in-One Setup Script v2
# install: 새 컴퓨터에 전체 환경 설치
# export:  현재 컴퓨터 설정을 레포로 추출
# =============================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
CLAUDE_JSON="$HOME/.claude.json"
VSCODE_SETTINGS_DIR="$HOME/Library/Application Support/Code/User"

# 색상
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

print_step() { echo -e "\n${BLUE}[$1/$2]${NC} $3"; }
print_ok() { echo -e "  ${GREEN}OK${NC} $1"; }
print_warn() { echo -e "  ${YELLOW}!!${NC} $1"; }
print_fail() { echo -e "  ${RED}XX${NC} $1"; }

# 쉘 감지
SHELL_NAME=$(basename "$SHELL")
if [[ "$SHELL_NAME" == "zsh" ]]; then
    SHELL_RC="$HOME/.zshrc"
elif [[ "$SHELL_NAME" == "bash" ]]; then
    SHELL_RC="$HOME/.bashrc"
else
    SHELL_RC="$HOME/.profile"
fi

# =============================================
# EXPORT 모드: 현재 컴퓨터 설정 추출
# =============================================
do_export() {
    TOTAL=5
    echo ""
    echo "========================================"
    echo "  Claude Setup - EXPORT"
    echo "  현재 설정을 레포로 추출합니다"
    echo "========================================"
    echo ""

    # 1. Claude 설정 파일 추출
    print_step 1 $TOTAL "Claude 설정 추출 중..."
    mkdir -p "$SCRIPT_DIR/claude"

    if [ -f "$CLAUDE_DIR/settings.json" ]; then
        cp "$CLAUDE_DIR/settings.json" "$SCRIPT_DIR/claude/settings.json"
        print_ok "settings.json (bypass permissions)"
    else
        print_warn "~/.claude/settings.json 없음 - 스킵"
    fi

    if [ -f "$CLAUDE_DIR/settings.local.json" ]; then
        cp "$CLAUDE_DIR/settings.local.json" "$SCRIPT_DIR/claude/settings.local.json"
        print_ok "settings.local.json (추가 권한)"
    else
        print_warn "~/.claude/settings.local.json 없음 - 스킵"
    fi

    # 2. MCP 서버 설정 추출
    print_step 2 $TOTAL "MCP 서버 설정 추출 중..."
    if [ -f "$CLAUDE_JSON" ]; then
        # 홈 경로를 $HOME 변수로 치환 (이식성)
        sed "s|$HOME|\\\$HOME|g" "$CLAUDE_JSON" > "$SCRIPT_DIR/claude.json"
        # MCP 서버 목록 출력
        MCP_COUNT=$(python3 -c "
import json
with open('$CLAUDE_JSON') as f:
    data = json.load(f)
for proj in data.get('projects', {}).values():
    for name in proj.get('mcpServers', {}):
        print(name)
" 2>/dev/null | wc -l | tr -d ' ')
        print_ok "MCP 서버 ${MCP_COUNT}개 추출 완료"
        python3 -c "
import json
with open('$CLAUDE_JSON') as f:
    data = json.load(f)
for proj in data.get('projects', {}).values():
    for name in proj.get('mcpServers', {}):
        print(f'       - {name}')
" 2>/dev/null
    else
        print_warn "~/.claude.json 없음 - MCP 설정 스킵"
    fi

    # 3. VSCode Claude 설정 추출
    print_step 3 $TOTAL "VSCode 설정 추출 중..."
    mkdir -p "$SCRIPT_DIR/vscode"

    VSCODE_SETTINGS="$VSCODE_SETTINGS_DIR/settings.json"
    if [ -f "$VSCODE_SETTINGS" ]; then
        # Claude 관련 설정만 추출
        python3 -c "
import json
with open('$VSCODE_SETTINGS') as f:
    data = json.load(f)
claude_settings = {k: v for k, v in data.items() if 'claude' in k.lower()}
if claude_settings:
    with open('$SCRIPT_DIR/vscode/claude-settings.json', 'w') as f:
        json.dump(claude_settings, f, indent=4)
    print(f'OK: Claude 관련 설정 {len(claude_settings)}개 추출')
    for k, v in claude_settings.items():
        print(f'       - {k}: {v}')
else:
    print('WARN: VSCode에 Claude 설정 없음')
" 2>/dev/null
    else
        print_warn "VSCode settings.json 없음 - 스킵"
    fi

    VSCODE_KEYBINDINGS="$VSCODE_SETTINGS_DIR/keybindings.json"
    if [ -f "$VSCODE_KEYBINDINGS" ]; then
        # Claude 관련 키바인딩 추출
        python3 -c "
import json
with open('$VSCODE_KEYBINDINGS') as f:
    data = json.load(f)
claude_keys = [k for k in data if 'claude' in json.dumps(k).lower() or 'terminal' in k.get('when', '')]
if claude_keys:
    with open('$SCRIPT_DIR/vscode/keybindings.json', 'w') as f:
        json.dump(claude_keys, f, indent=4)
    print(f'OK: 키바인딩 {len(claude_keys)}개 추출')
else:
    print('INFO: Claude 관련 키바인딩 없음')
" 2>/dev/null
    else
        print_warn "VSCode keybindings.json 없음 - 스킵"
    fi

    # 4. 설치된 도구 버전 기록
    print_step 4 $TOTAL "설치된 도구 버전 기록 중..."
    {
        echo "# 설치 환경 스냅샷"
        echo "# 추출 시점: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "# OS: $(uname -s) $(uname -m)"
        echo ""
        echo "node=$(node --version 2>/dev/null || echo 'not installed')"
        echo "npm=$(npm --version 2>/dev/null || echo 'not installed')"
        echo "claude=$(claude --version 2>/dev/null || echo 'not installed')"
        echo "uv=$(uv --version 2>/dev/null || echo 'not installed')"
        echo "superclaude=$(superclaude --version 2>/dev/null || echo 'not installed')"
        echo "git=$(git --version 2>/dev/null || echo 'not installed')"
    } > "$SCRIPT_DIR/versions.txt"
    print_ok "versions.txt 저장 완료"

    # 5. 요약
    print_step 5 $TOTAL "추출 완료!"
    echo ""
    echo "========================================"
    echo "  추출된 파일:"
    echo "========================================"
    echo ""
    echo "  claude/settings.json        - bypass permissions"
    echo "  claude/settings.local.json   - 추가 권한"
    echo "  claude.json                  - MCP 서버 설정"
    echo "  vscode/claude-settings.json  - VSCode Claude 설정"
    echo "  versions.txt                 - 도구 버전 기록"
    echo ""
    echo "  다음 단계:"
    echo "    git add -A && git commit -m 'update settings' && git push"
    echo ""
}

# =============================================
# INSTALL 모드: 새 컴퓨터에 전체 설치
# =============================================
do_install() {
    TOTAL=8
    echo ""
    echo "========================================"
    echo "  Claude Code All-in-One Setup"
    echo "  Claude + SuperClaude + MCP + VSCode"
    echo "========================================"
    echo ""

    # STEP 1: 필수 도구 확인 (Node.js, npm)
    print_step 1 $TOTAL "필수 도구 확인 중..."

    if ! command -v node &> /dev/null; then
        print_fail "Node.js가 설치되어 있지 않습니다."
        echo ""
        echo "  Node.js 설치 방법:"
        echo "    macOS:  brew install node"
        echo "    Linux:  curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash - && sudo apt-get install -y nodejs"
        echo ""
        read -p "  Homebrew로 설치할까요? (y/n): " install_node
        if [[ "$install_node" == "y" || "$install_node" == "Y" ]]; then
            if ! command -v brew &> /dev/null; then
                echo "  Homebrew 설치 중..."
                /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
            fi
            brew install node
            print_ok "Node.js 설치 완료: $(node --version)"
        else
            print_fail "Node.js 없이는 계속할 수 없습니다."
            exit 1
        fi
    else
        print_ok "Node.js $(node --version)"
    fi

    if ! command -v npm &> /dev/null; then
        print_fail "npm이 없습니다. Node.js를 재설치해주세요."
        exit 1
    else
        print_ok "npm $(npm --version)"
    fi

    # STEP 2: Claude Code 설치
    print_step 2 $TOTAL "Claude Code 설치 확인 중..."

    if ! command -v claude &> /dev/null; then
        print_warn "Claude Code가 설치되어 있지 않습니다. 설치 중..."
        npm install -g @anthropic-ai/claude-code
        print_ok "Claude Code 설치 완료"
    else
        print_ok "Claude Code $(claude --version 2>/dev/null || echo 'installed')"
    fi

    # STEP 3: Bypass Permissions 설정
    print_step 3 $TOTAL "Bypass Permissions 설정 중..."

    mkdir -p "$CLAUDE_DIR"

    backup_and_copy() {
        local src="$1"
        local dst="$2"
        local name="$3"
        if [ -f "$dst" ]; then
            cp "$dst" "${dst}.backup.$(date +%s)"
            print_warn "$name 기존 파일 백업됨"
        fi
        cp "$src" "$dst"
        print_ok "$name 설정 완료"
    }

    backup_and_copy "$SCRIPT_DIR/claude/settings.json" "$CLAUDE_DIR/settings.json" "settings.json (bypass permissions)"
    if [ -f "$SCRIPT_DIR/claude/settings.local.json" ]; then
        backup_and_copy "$SCRIPT_DIR/claude/settings.local.json" "$CLAUDE_DIR/settings.local.json" "settings.local.json (추가 권한)"
    fi

    # STEP 4: MCP 서버 설정
    print_step 4 $TOTAL "MCP 서버 설정 중..."

    if [ -f "$CLAUDE_JSON" ]; then
        cp "$CLAUDE_JSON" "${CLAUDE_JSON}.backup.$(date +%s)"
        print_warn "기존 ~/.claude.json 백업됨"
    fi

    # $HOME 경로를 실제 홈 디렉토리로 치환
    sed "s|\\\$HOME|$HOME|g" "$SCRIPT_DIR/claude.json" > "$CLAUDE_JSON"

    python3 -c "
import json
with open('$CLAUDE_JSON') as f:
    data = json.load(f)
for proj in data.get('projects', {}).values():
    for name in proj.get('mcpServers', {}):
        print(f'  OK {name}')
" 2>/dev/null || print_ok "MCP 서버 설정 완료"

    # STEP 5: VSCode Claude 설정 적용
    print_step 5 $TOTAL "VSCode Claude 설정 적용 중..."

    VSCODE_SETTINGS="$VSCODE_SETTINGS_DIR/settings.json"
    CLAUDE_VSCODE="$SCRIPT_DIR/vscode/claude-settings.json"

    if [ -f "$CLAUDE_VSCODE" ]; then
        mkdir -p "$VSCODE_SETTINGS_DIR"
        if [ -f "$VSCODE_SETTINGS" ]; then
            # 기존 VSCode 설정에 Claude 설정 병합
            python3 -c "
import json
with open('$VSCODE_SETTINGS') as f:
    existing = json.load(f)
with open('$CLAUDE_VSCODE') as f:
    claude = json.load(f)
existing.update(claude)
with open('$VSCODE_SETTINGS', 'w') as f:
    json.dump(existing, f, indent=4)
print('OK: VSCode Claude 설정 병합 완료')
for k, v in claude.items():
    print(f'       - {k}: {v}')
" 2>/dev/null
        else
            cp "$CLAUDE_VSCODE" "$VSCODE_SETTINGS"
            print_ok "VSCode settings.json 생성 완료"
        fi
    else
        print_warn "vscode/claude-settings.json 없음 - 스킵"
    fi

    # STEP 6: SuperClaude 설치
    print_step 6 $TOTAL "SuperClaude 설치 확인 중..."

    # uv 설치 확인
    if ! command -v uv &> /dev/null; then
        print_warn "uv가 설치되어 있지 않습니다. 설치 중..."
        curl -LsSf https://astral.sh/uv/install.sh | sh
        export PATH="$HOME/.local/bin:$PATH"
        if ! grep -q '.local/bin' "$SHELL_RC" 2>/dev/null; then
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_RC"
        fi
        print_ok "uv 설치 완료: $(uv --version)"
    else
        print_ok "uv $(uv --version)"
    fi

    # SuperClaude 설치
    if ! command -v superclaude &> /dev/null; then
        print_warn "SuperClaude가 설치되어 있지 않습니다. 설치 중..."
        SUPERCLAUDE_DIR="$HOME/SuperClaude_Framework"

        if [ ! -d "$SUPERCLAUDE_DIR" ]; then
            git clone https://github.com/SuperClaude-Org/SuperClaude_Framework.git "$SUPERCLAUDE_DIR"
            print_ok "SuperClaude 소스 클론 완료"
        fi

        cd "$SUPERCLAUDE_DIR"
        uv tool install --editable ".[dev]"
        cd "$SCRIPT_DIR"
        print_ok "SuperClaude 설치 완료"
    else
        print_ok "SuperClaude $(superclaude --version 2>/dev/null)"
    fi

    # superclaude install로 커맨드 설치
    print_warn "SuperClaude 커맨드 설치 중..."
    superclaude install 2>/dev/null && print_ok "SuperClaude 커맨드 설치 완료" || print_warn "superclaude install 스킵 (이미 설치됨)"

    # STEP 7: 환경변수 설정
    print_step 7 $TOTAL "환경변수 확인 중..."

    if [ -z "$GITHUB_PERSONAL_ACCESS_TOKEN" ]; then
        print_warn "GITHUB_PERSONAL_ACCESS_TOKEN이 설정되지 않았습니다."
        echo ""
        echo "  GitHub MCP를 사용하려면 토큰이 필요합니다."
        echo "  토큰 발급: https://github.com/settings/tokens"
        echo ""
        read -p "  토큰을 지금 입력하시겠습니까? (입력/n): " gh_token
        if [[ "$gh_token" != "n" && "$gh_token" != "N" && -n "$gh_token" ]]; then
            echo "export GITHUB_PERSONAL_ACCESS_TOKEN=\"$gh_token\"" >> "$SHELL_RC"
            export GITHUB_PERSONAL_ACCESS_TOKEN="$gh_token"
            print_ok "GitHub 토큰이 $SHELL_RC에 저장됨"
        else
            print_warn "나중에 직접 설정하세요:"
            echo "  echo 'export GITHUB_PERSONAL_ACCESS_TOKEN=\"ghp_xxx\"' >> $SHELL_RC"
        fi
    else
        print_ok "GITHUB_PERSONAL_ACCESS_TOKEN 설정됨"
    fi

    # STEP 8: 검증
    print_step 8 $TOTAL "설치 검증 중..."

    echo ""
    PASS=0
    TOTAL_CHECK=0

    check() {
        TOTAL_CHECK=$((TOTAL_CHECK + 1))
        if $1 &> /dev/null; then
            print_ok "$2"
            PASS=$((PASS + 1))
        else
            print_fail "$2"
        fi
    }

    check "command -v claude" "Claude Code"
    check "command -v superclaude" "SuperClaude"
    check "command -v uv" "uv"
    check "test -f $CLAUDE_DIR/settings.json" "Bypass Permissions"
    check "test -f $CLAUDE_DIR/settings.local.json" "Local Permissions"
    check "test -f $CLAUDE_JSON" "MCP 서버 설정"
    check "test -d $CLAUDE_DIR/commands/sc" "SuperClaude 커맨드"

    echo ""
    echo "========================================"
    echo "  설치 완료! ($PASS/$TOTAL_CHECK 항목 성공)"
    echo "========================================"
    echo ""
    echo "  다음 단계:"
    if [ -z "$GITHUB_PERSONAL_ACCESS_TOKEN" ]; then
        echo "    1. GITHUB_PERSONAL_ACCESS_TOKEN 환경변수 설정"
        echo "    2. source $SHELL_RC"
        echo "    3. claude 명령어로 시작!"
    else
        echo "    1. source $SHELL_RC"
        echo "    2. claude 명령어로 시작!"
    fi
    echo ""
}

# =============================================
# 메인: 명령어 분기
# =============================================
case "${1:-}" in
    export)
        do_export
        ;;
    install)
        do_install
        ;;
    *)
        echo ""
        echo "사용법:"
        echo "  ./setup.sh install   새 컴퓨터에 전체 환경 설치"
        echo "  ./setup.sh export    현재 설정을 레포로 추출 (업데이트용)"
        echo ""
        echo "처음이라면: ./setup.sh install"
        echo "설정 바꾼 후: ./setup.sh export && git add -A && git commit -m 'update' && git push"
        echo ""
        ;;
esac
