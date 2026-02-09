# Claude Code All-in-One Setup

새 컴퓨터에서 **Claude Code + SuperClaude + MCP + VSCode** 전체 환경을 한 번에 설정합니다.
Mac / Windows 모두 지원.

## 새 컴퓨터에서 설치

### Mac / Linux
```bash
git clone https://github.com/June-won/claude-setup.git
cd claude-setup
./setup.sh install
```

### Windows (PowerShell)
```powershell
git clone https://github.com/June-won/claude-setup.git
cd claude-setup
.\setup.ps1 install
```

## 설정 변경 후 업데이트

MCP 추가하거나, 설정 바꾸거나, 새로운 도구 설치했을 때:

### Mac / Linux
```bash
cd claude-setup
./setup.sh export
git add -A && git commit -m "update settings" && git push
```

### Windows (PowerShell)
```powershell
cd claude-setup
.\setup.ps1 export
git add -A; git commit -m "update settings"; git push
```

## 다른 컴퓨터에서 동기화

```bash
cd claude-setup
git pull
./setup.sh install    # Mac/Linux
.\setup.ps1 install   # Windows
```

## 자동으로 관리되는 항목

| # | 항목 | 설명 |
|---|------|------|
| 1 | **Node.js / npm** | 없으면 자동 설치 (Mac: Homebrew, Win: winget) |
| 2 | **Claude Code** | `npm install -g @anthropic-ai/claude-code` + 버전 비교 업데이트 |
| 3 | **Permissions** | bypass 모드 또는 개별 권한 (병합 방식) |
| 4 | **MCP 서버** | 기존 서버 유지 + 새 서버 추가 (병합) |
| 5 | **VSCode 설정** | Claude 관련 설정만 병합 |
| 6 | **uv + SuperClaude** | `/sc:` 커맨드 |
| 7 | **환경변수** | GitHub 토큰 (대화형 입력) |

## 주의: VSCode에서 bypass 모드 활성화

`~/.claude/settings.json`에 `bypassPermissions`를 설정해도 **VSCode 확장에서는 별도 설정이 필요**합니다 (알려진 버그).
이 스크립트가 자동으로 아래 VSCode 설정을 적용합니다:

```json
{
    "claude.enableBypassPermissions": true,
    "claudeCode.allowDangerouslySkipPermissions": true,
    "claudeCode.initialPermissionMode": "bypassPermissions"
}
```

만약 install 후에도 bypass가 안 되면 VSCode 설정(`Ctrl+,`)에서 `bypass` 검색 후 직접 체크하세요.

## 핵심: 병합 방식

install 시 **기존 설정을 덮어쓰지 않고 병합**합니다:
- **MCP 서버**: 기존 서버 유지 + 레포에만 있는 서버 추가
- **Permissions**: 기존 허용 목록 유지 + 레포 설정 추가
- **VSCode**: Claude 관련 설정만 업데이트

## 유일하게 수동으로 해야 하는 것

**GitHub Personal Access Token** - 보안상 자동 포함 불가

```bash
# 토큰 발급: https://github.com/settings/tokens
# install 실행 시 대화형으로 입력하거나, 직접:

# Mac:
echo 'export GITHUB_PERSONAL_ACCESS_TOKEN="ghp_xxx"' >> ~/.zshrc

# Windows (PowerShell):
[System.Environment]::SetEnvironmentVariable("GITHUB_PERSONAL_ACCESS_TOKEN", "ghp_xxx", "User")
```

## 파일 구조

```
claude-setup/
├── setup.sh                      # Mac/Linux 설치 스크립트
├── setup.ps1                     # Windows PowerShell 설치 스크립트
├── claude/
│   ├── settings.json             # permissions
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
  export (현재 상태 캡처)
  Mac:  ./setup.sh export
  Win:  .\setup.ps1 export
        |
        v
  git commit && push
        |
        v
  다른 컴퓨터에서 pull
        |
        v
  install (병합 적용)
  Mac:  ./setup.sh install
  Win:  .\setup.ps1 install
```
