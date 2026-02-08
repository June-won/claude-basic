# Claude Code All-in-One Setup

새 컴퓨터에서 **Claude Code + SuperClaude + MCP + VSCode** 전체 환경을 한 번에 설정합니다.

## 새 컴퓨터에서 설치

```bash
git clone https://github.com/YOUR_USERNAME/claude-setup.git
cd claude-setup
./setup.sh install
```

## 설정 변경 후 업데이트

MCP 추가하거나, 설정 바꾸거나, 새로운 도구 설치했을 때:

```bash
cd claude-setup
./setup.sh export
git add -A && git commit -m "update settings" && git push
```

## 자동으로 관리되는 항목

| # | 항목 | 설명 |
|---|------|------|
| 1 | **Node.js / npm** | 없으면 Homebrew로 자동 설치 |
| 2 | **Claude Code** | `npm install -g @anthropic-ai/claude-code` |
| 3 | **Bypass Permissions** | 모든 도구 자동 승인 |
| 4 | **MCP 서버** | context7, playwright, supabase, firebase, github, vercel |
| 5 | **VSCode 설정** | Enter 키 동작, bypass 모드 등 Claude 관련 설정 |
| 6 | **uv + SuperClaude** | `/sc:` 커맨드 31개 |
| 7 | **환경변수** | GitHub 토큰 (대화형 입력) |

## 유일하게 수동으로 해야 하는 것

**GitHub Personal Access Token** - 보안상 자동 포함 불가

```bash
# 토큰 발급: https://github.com/settings/tokens
# setup.sh install 실행 시 대화형으로 입력하거나, 직접:
echo 'export GITHUB_PERSONAL_ACCESS_TOKEN="ghp_xxx"' >> ~/.zshrc
```

## 파일 구조

```
claude-setup/
├── setup.sh                      # install / export 듀얼 스크립트
├── claude/
│   ├── settings.json             # bypass permissions
│   └── settings.local.json       # 추가 권한
├── claude.json                   # MCP 서버 설정
├── vscode/
│   ├── claude-settings.json      # VSCode Claude 설정
│   └── keybindings.json          # 키바인딩 (있을 경우)
├── versions.txt                  # 도구 버전 스냅샷
└── README.md
```

## 워크플로우

```
설정 변경 (MCP 추가, 설정 수정 등)
        |
        v
  ./setup.sh export    <-- 현재 상태 캡처
        |
        v
  git commit && push   <-- 레포에 반영
        |
        v
  다른 컴퓨터에서 pull  <-- 동기화
        |
        v
  ./setup.sh install   <-- 적용
```
