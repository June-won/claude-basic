# =============================================
# Claude Code All-in-One Setup Script (Windows)
# install: 새 컴퓨터에 전체 환경 설치
# export:  현재 컴퓨터 설정을 레포로 추출
# =============================================

param(
    [Parameter(Position = 0)]
    [ValidateSet("install", "export", "")]
    [string]$Action
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = Join-Path $env:USERPROFILE ".claude"
$ClaudeJson = Join-Path $env:USERPROFILE ".claude.json"
$VSCodeSettingsDir = Join-Path $env:APPDATA "Code\User"

# 색상 출력 헬퍼
function Write-Step($num, $total, $msg) { Write-Host "`n[$num/$total] $msg" -ForegroundColor Blue }
function Write-Ok($msg) { Write-Host "  OK $msg" -ForegroundColor Green }
function Write-Warn($msg) { Write-Host "  !! $msg" -ForegroundColor Yellow }
function Write-Fail($msg) { Write-Host "  XX $msg" -ForegroundColor Red }

# =============================================
# EXPORT 모드
# =============================================
function Do-Export {
    $Total = 5
    Write-Host ""
    Write-Host "========================================"
    Write-Host "  Claude Setup - EXPORT (Windows)"
    Write-Host "  현재 설정을 레포로 추출합니다"
    Write-Host "========================================"

    # 1. Claude 설정 파일 추출
    Write-Step 1 $Total "Claude 설정 추출 중..."
    $claudeExportDir = Join-Path $ScriptDir "claude"
    if (!(Test-Path $claudeExportDir)) { New-Item -ItemType Directory -Path $claudeExportDir | Out-Null }

    $settingsPath = Join-Path $ClaudeDir "settings.json"
    if (Test-Path $settingsPath) {
        Copy-Item $settingsPath (Join-Path $claudeExportDir "settings.json") -Force
        Write-Ok "settings.json (permissions)"
    } else {
        Write-Warn "~/.claude/settings.json 없음 - 스킵"
    }

    $settingsLocalPath = Join-Path $ClaudeDir "settings.local.json"
    if (Test-Path $settingsLocalPath) {
        Copy-Item $settingsLocalPath (Join-Path $claudeExportDir "settings.local.json") -Force
        Write-Ok "settings.local.json (추가 권한)"
    } else {
        Write-Warn "~/.claude/settings.local.json 없음 - 스킵"
    }

    # 2. MCP 서버 설정 추출
    Write-Step 2 $Total "MCP 서버 설정 추출 중..."
    if (Test-Path $ClaudeJson) {
        $content = Get-Content $ClaudeJson -Raw -Encoding UTF8
        # 홈 경로를 ${HOME} 변수로 치환 (이식성)
        $content = $content.Replace($env:USERPROFILE, '${HOME}').Replace($env:USERPROFILE.Replace('\', '/'), '${HOME}')
        $content | Set-Content (Join-Path $ScriptDir "claude.json") -Encoding UTF8

        try {
            $mcpData = Get-Content $ClaudeJson -Raw -Encoding UTF8 | ConvertFrom-Json
            $serverNames = @()
            foreach ($proj in $mcpData.projects.PSObject.Properties) {
                if ($proj.Value.mcpServers) {
                    foreach ($srv in $proj.Value.mcpServers.PSObject.Properties) {
                        $serverNames += $srv.Name
                    }
                }
            }
            Write-Ok "MCP 서버 $($serverNames.Count)개 추출 완료"
            $serverNames | ForEach-Object { Write-Host "       - $_" }
        } catch {
            Write-Ok "MCP 서버 설정 추출 완료"
        }
    } else {
        Write-Warn "~/.claude.json 없음 - MCP 설정 스킵"
    }

    # 3. VSCode Claude 설정 추출
    Write-Step 3 $Total "VSCode 설정 추출 중..."
    $vscodeExportDir = Join-Path $ScriptDir "vscode"
    if (!(Test-Path $vscodeExportDir)) { New-Item -ItemType Directory -Path $vscodeExportDir | Out-Null }

    $vscodeSettings = Join-Path $VSCodeSettingsDir "settings.json"
    if (Test-Path $vscodeSettings) {
        try {
            # VSCode settings.json은 주석이 있을 수 있으므로 주석 제거 후 파싱
            $raw = Get-Content $vscodeSettings -Raw -Encoding UTF8
            $cleaned = $raw -replace '//.*$' -replace '/\*[\s\S]*?\*/'
            $allSettings = $cleaned | ConvertFrom-Json
            $claudeSettings = [PSCustomObject]@{}
            foreach ($prop in $allSettings.PSObject.Properties) {
                if ($prop.Name -match "claude") {
                    $claudeSettings | Add-Member -NotePropertyName $prop.Name -NotePropertyValue $prop.Value
                }
            }
            if ($claudeSettings.PSObject.Properties.Count -gt 0) {
                $claudeSettings | ConvertTo-Json -Depth 10 | Set-Content (Join-Path $vscodeExportDir "claude-settings.json") -Encoding UTF8
                Write-Ok "Claude 관련 설정 $($claudeSettings.PSObject.Properties.Count)개 추출"
            } else {
                Write-Warn "VSCode에 Claude 설정 없음"
            }
        } catch {
            Write-Warn "VSCode settings.json 파싱 실패: $_"
        }
    } else {
        Write-Warn "VSCode settings.json 없음 - 스킵"
    }

    # 4. 설치된 도구 버전 기록
    Write-Step 4 $Total "설치된 도구 버전 기록 중..."
    $versions = @(
        "# 설치 환경 스냅샷"
        "# 추출 시점: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
        "# OS: Windows $([System.Environment]::OSVersion.Version)"
        ""
    )

    $toolChecks = @(
        @{ Name = "node"; Cmd = "node --version" }
        @{ Name = "npm"; Cmd = "npm --version" }
        @{ Name = "claude"; Cmd = "claude --version" }
        @{ Name = "uv"; Cmd = "uv --version" }
        @{ Name = "superclaude"; Cmd = "superclaude --version" }
        @{ Name = "git"; Cmd = "git --version" }
    )
    foreach ($tool in $toolChecks) {
        try {
            $ver = Invoke-Expression $tool.Cmd 2>$null
            if (!$ver) { $ver = "not installed" }
        } catch {
            $ver = "not installed"
        }
        $versions += "$($tool.Name)=$ver"
    }
    $versions | Set-Content (Join-Path $ScriptDir "versions.txt") -Encoding UTF8
    Write-Ok "versions.txt 저장 완료"

    # 5. 요약
    Write-Step 5 $Total "추출 완료!"
    Write-Host ""
    Write-Host "========================================"
    Write-Host "  추출된 파일:" -ForegroundColor Cyan
    Write-Host "========================================"
    Write-Host ""
    Write-Host "  claude/settings.json        - permissions"
    Write-Host "  claude/settings.local.json   - 추가 권한"
    Write-Host "  claude.json                  - MCP 서버 설정"
    Write-Host "  vscode/claude-settings.json  - VSCode Claude 설정"
    Write-Host "  versions.txt                 - 도구 버전 기록"
    Write-Host ""
    Write-Host "  다음 단계:" -ForegroundColor Yellow
    Write-Host '    git add -A; git commit -m "update settings"; git push'
    Write-Host ""
}

# =============================================
# INSTALL 모드
# =============================================
function Do-Install {
    $Total = 8
    Write-Host ""
    Write-Host "========================================"
    Write-Host "  Claude Code All-in-One Setup (Windows)"
    Write-Host "  Claude + SuperClaude + MCP + VSCode"
    Write-Host "========================================"

    # STEP 1: 필수 도구 확인
    Write-Step 1 $Total "필수 도구 확인 중..."

    if (!(Get-Command node -ErrorAction SilentlyContinue)) {
        Write-Fail "Node.js가 설치되어 있지 않습니다."
        Write-Host ""
        Write-Host "  Node.js 설치 방법:"
        Write-Host "    winget install OpenJS.NodeJS.LTS"
        Write-Host "    또는 https://nodejs.org 에서 다운로드"
        Write-Host ""
        $install = Read-Host "  winget으로 설치할까요? (y/n)"
        if ($install -eq "y") {
            winget install OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
            # PATH 갱신
            $env:PATH = [System.Environment]::GetEnvironmentVariable("PATH", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("PATH", "User")
            Write-Ok "Node.js 설치 완료"
        } else {
            Write-Fail "Node.js 없이는 계속할 수 없습니다."
            exit 1
        }
    } else {
        Write-Ok "Node.js $(node --version)"
    }

    if (!(Get-Command npm -ErrorAction SilentlyContinue)) {
        Write-Fail "npm이 없습니다. Node.js를 재설치해주세요."
        exit 1
    } else {
        Write-Ok "npm $(npm --version)"
    }

    # STEP 2: Claude Code 설치/업데이트
    Write-Step 2 $Total "Claude Code 설치 확인 중..."

    if (!(Get-Command claude -ErrorAction SilentlyContinue)) {
        Write-Warn "Claude Code가 설치되어 있지 않습니다. 설치 중..."
        npm install -g @anthropic-ai/claude-code
        Write-Ok "Claude Code 설치 완료"
    } else {
        $currentVer = (claude --version 2>$null).Trim()
        $repoVer = ""
        $versionsFile = Join-Path $ScriptDir "versions.txt"
        if (Test-Path $versionsFile) {
            $line = Get-Content $versionsFile | Where-Object { $_ -match "^claude=" }
            if ($line) { $repoVer = ($line -replace "^claude=", "").Trim() }
        }

        if ($repoVer -and $currentVer -and ($repoVer -ne $currentVer)) {
            Write-Warn "버전 차이 감지: 현재 [$currentVer] -> 레포 [$repoVer]"
            $update = Read-Host "  업데이트할까요? (y/n)"
            if ($update -eq "y") {
                npm install -g @anthropic-ai/claude-code
                Write-Ok "Claude Code 업데이트 완료: $(claude --version)"
            } else {
                Write-Ok "Claude Code $currentVer (업데이트 스킵)"
            }
        } else {
            Write-Ok "Claude Code $currentVer"
        }
    }

    # STEP 3: Permissions 설정 (병합)
    Write-Step 3 $Total "Permissions 설정 중..."

    if (!(Test-Path $ClaudeDir)) { New-Item -ItemType Directory -Path $ClaudeDir | Out-Null }

    $repoSettings = Join-Path $ScriptDir "claude\settings.json"
    $dstSettings = Join-Path $ClaudeDir "settings.json"

    if (Test-Path $repoSettings) {
        if (Test-Path $dstSettings) {
            try {
                $existing = Get-Content $dstSettings -Raw -Encoding UTF8 | ConvertFrom-Json
                $repo = Get-Content $repoSettings -Raw -Encoding UTF8 | ConvertFrom-Json

                # 레포가 bypassPermissions인 경우 → 그대로 적용 (더 상위 권한)
                if ($repo.permissions.defaultMode -eq "bypassPermissions") {
                    # 기존 additionalDirectories 유지
                    if ($existing.permissions.additionalDirectories) {
                        if (!$repo.permissions.PSObject.Properties["additionalDirectories"]) {
                            $repo.permissions | Add-Member -NotePropertyName "additionalDirectories" -NotePropertyValue $existing.permissions.additionalDirectories
                        }
                    }
                    $backup = "$dstSettings.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
                    Copy-Item $dstSettings $backup -Force
                    $repo | ConvertTo-Json -Depth 10 | Set-Content $dstSettings -Encoding UTF8
                    Write-Ok "settings.json 적용 (bypassPermissions + 기존 디렉토리 유지)"
                    Write-Warn "백업: $backup"
                } else {
                    # permissions.allow 배열 병합
                    $existingAllow = @()
                    if ($existing.permissions.allow) { $existingAllow = @($existing.permissions.allow) }
                    $repoAllow = @()
                    if ($repo.permissions.allow) { $repoAllow = @($repo.permissions.allow) }
                    $mergedAllow = @($existingAllow + $repoAllow | Select-Object -Unique)

                    $existing.permissions.allow = $mergedAllow
                    $backup = "$dstSettings.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
                    Copy-Item $dstSettings $backup -Force
                    $existing | ConvertTo-Json -Depth 10 | Set-Content $dstSettings -Encoding UTF8
                    Write-Ok "settings.json 병합 완료 (기존 + 레포 권한 합침)"
                    Write-Warn "백업: $backup"
                }
            } catch {
                Write-Warn "병합 실패, 레포 설정으로 대체: $_"
                $backup = "$dstSettings.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
                Copy-Item $dstSettings $backup -Force
                Copy-Item $repoSettings $dstSettings -Force
            }
        } else {
            Copy-Item $repoSettings $dstSettings -Force
            Write-Ok "settings.json 설정 완료"
        }
    }

    $repoSettingsLocal = Join-Path $ScriptDir "claude\settings.local.json"
    if (Test-Path $repoSettingsLocal) {
        $dstLocal = Join-Path $ClaudeDir "settings.local.json"
        if (Test-Path $dstLocal) {
            $backup = "$dstLocal.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
            Copy-Item $dstLocal $backup -Force
            Write-Warn "settings.local.json 백업: $backup"
        }
        Copy-Item $repoSettingsLocal $dstLocal -Force
        Write-Ok "settings.local.json 설정 완료"
    }

    # STEP 4: MCP 서버 설정 (병합)
    Write-Step 4 $Total "MCP 서버 설정 중..."

    $repoClaudeJson = Join-Path $ScriptDir "claude.json"
    if (Test-Path $repoClaudeJson) {
        # ${HOME} 경로를 실제 홈 디렉토리로 치환
        $content = Get-Content $repoClaudeJson -Raw -Encoding UTF8
        $content = $content.Replace('${HOME}', $env:USERPROFILE).Replace('$HOME', $env:USERPROFILE)
        $repoMcp = $content | ConvertFrom-Json

        if (Test-Path $ClaudeJson) {
            try {
                $existingMcp = Get-Content $ClaudeJson -Raw -Encoding UTF8 | ConvertFrom-Json
                $backup = "$ClaudeJson.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
                Copy-Item $ClaudeJson $backup -Force
                Write-Warn "기존 ~/.claude.json 백업: $backup"

                # MCP 서버 병합: 기존 서버 유지 + 레포에만 있는 서버 추가
                $added = 0
                $kept = 0
                foreach ($projKey in $repoMcp.projects.PSObject.Properties.Name) {
                    $repoServers = $repoMcp.projects.$projKey.mcpServers
                    if (!$repoServers) { continue }

                    if ($existingMcp.projects.PSObject.Properties[$projKey]) {
                        $existingServers = $existingMcp.projects.$projKey.mcpServers
                        if (!$existingServers) {
                            $existingMcp.projects.$projKey | Add-Member -NotePropertyName "mcpServers" -NotePropertyValue $repoServers
                            $added += $repoServers.PSObject.Properties.Count
                            continue
                        }
                        foreach ($srv in $repoServers.PSObject.Properties) {
                            if ($null -eq $existingServers.PSObject.Properties[$srv.Name]) {
                                $existingServers | Add-Member -NotePropertyName $srv.Name -NotePropertyValue $srv.Value
                                Write-Ok "MCP 추가: $($srv.Name)"
                                $added++
                            } else {
                                Write-Host "       - $($srv.Name) (이미 있음, 유지)" -ForegroundColor Gray
                                $kept++
                            }
                        }
                    } else {
                        $existingMcp.projects | Add-Member -NotePropertyName $projKey -NotePropertyValue $repoMcp.projects.$projKey
                        Write-Ok "프로젝트 추가: $projKey"
                        $added += $repoServers.PSObject.Properties.Count
                    }
                }

                $existingMcp | ConvertTo-Json -Depth 20 | Set-Content $ClaudeJson -Encoding UTF8
                Write-Ok "MCP 서버 병합 완료 (추가 ${added}개, 유지 ${kept}개)"
            } catch {
                Write-Warn "병합 실패, 레포 설정으로 대체: $_"
                $content | Set-Content $ClaudeJson -Encoding UTF8
            }
        } else {
            $content | Set-Content $ClaudeJson -Encoding UTF8
            Write-Ok "MCP 서버 설정 완료"
        }
    }

    # STEP 5: VSCode Claude 설정 적용
    Write-Step 5 $Total "VSCode Claude 설정 적용 중..."

    $claudeVscode = Join-Path $ScriptDir "vscode\claude-settings.json"
    if (Test-Path $claudeVscode) {
        $vscodeSettings = Join-Path $VSCodeSettingsDir "settings.json"
        if (!(Test-Path $VSCodeSettingsDir)) { New-Item -ItemType Directory -Path $VSCodeSettingsDir -Force | Out-Null }

        if (Test-Path $vscodeSettings) {
            try {
                $raw = Get-Content $vscodeSettings -Raw -Encoding UTF8
                $cleaned = $raw -replace '//.*$' -replace '/\*[\s\S]*?\*/'
                $existing = $cleaned | ConvertFrom-Json
                $claude = Get-Content $claudeVscode -Raw -Encoding UTF8 | ConvertFrom-Json
                foreach ($prop in $claude.PSObject.Properties) {
                    if ($existing.PSObject.Properties[$prop.Name]) {
                        $existing.$($prop.Name) = $prop.Value
                    } else {
                        $existing | Add-Member -NotePropertyName $prop.Name -NotePropertyValue $prop.Value
                    }
                    Write-Host "       - $($prop.Name)" -ForegroundColor Gray
                }
                $existing | ConvertTo-Json -Depth 10 | Set-Content $vscodeSettings -Encoding UTF8
                Write-Ok "VSCode Claude 설정 병합 완료"
            } catch {
                Write-Warn "VSCode 설정 병합 실패: $_"
            }
        } else {
            Copy-Item $claudeVscode $vscodeSettings -Force
            Write-Ok "VSCode settings.json 생성 완료"
        }
    } else {
        Write-Warn "vscode/claude-settings.json 없음 - 스킵"
    }

    # STEP 6: SuperClaude 설치/업데이트
    Write-Step 6 $Total "SuperClaude 설치 확인 중..."

    # uv 확인
    if (!(Get-Command uv -ErrorAction SilentlyContinue)) {
        Write-Warn "uv가 설치되어 있지 않습니다. 설치 중..."
        Invoke-RestMethod https://astral.sh/uv/install.ps1 | Invoke-Expression
        $env:PATH = "$env:USERPROFILE\.local\bin;$env:PATH"
        Write-Ok "uv 설치 완료"
    } else {
        Write-Ok "uv $(uv --version)"
    }

    # SuperClaude 확인
    if (!(Get-Command superclaude -ErrorAction SilentlyContinue)) {
        Write-Warn "SuperClaude가 설치되어 있지 않습니다. 설치 중..."
        $scDir = Join-Path $env:USERPROFILE "SuperClaude_Framework"
        if (!(Test-Path $scDir)) {
            git clone https://github.com/SuperClaude-Org/SuperClaude_Framework.git $scDir
            Write-Ok "SuperClaude 소스 클론 완료"
        }
        Push-Location $scDir
        uv tool install --editable ".[dev]"
        Pop-Location
        Write-Ok "SuperClaude 설치 완료"
    } else {
        $currentSc = (superclaude --version 2>$null).Trim()
        $repoSc = ""
        $versionsFile = Join-Path $ScriptDir "versions.txt"
        if (Test-Path $versionsFile) {
            $line = Get-Content $versionsFile | Where-Object { $_ -match "^superclaude=" }
            if ($line) { $repoSc = ($line -replace "^superclaude=", "").Trim() }
        }

        if ($repoSc -and $currentSc -and ($repoSc -ne $currentSc)) {
            Write-Warn "버전 차이: 현재 [$currentSc] -> 레포 [$repoSc]"
            $update = Read-Host "  업데이트할까요? (y/n)"
            if ($update -eq "y") {
                $scDir = Join-Path $env:USERPROFILE "SuperClaude_Framework"
                if (Test-Path $scDir) {
                    Push-Location $scDir
                    git pull
                    uv tool install --editable ".[dev]" --force
                    Pop-Location
                }
                Write-Ok "SuperClaude 업데이트 완료"
            } else {
                Write-Ok "SuperClaude $currentSc (업데이트 스킵)"
            }
        } else {
            Write-Ok "SuperClaude $currentSc"
        }
    }

    # superclaude install
    Write-Host "  SuperClaude 커맨드 설치 중..." -ForegroundColor Yellow
    try {
        superclaude install 2>$null
        Write-Ok "SuperClaude 커맨드 설치 완료"
    } catch {
        Write-Warn "superclaude install 스킵 (이미 설치됨)"
    }

    # STEP 7: 환경변수 확인
    Write-Step 7 $Total "환경변수 확인 중..."

    $ghToken = [System.Environment]::GetEnvironmentVariable("GITHUB_PERSONAL_ACCESS_TOKEN", "User")
    if (!$ghToken -and !$env:GITHUB_PERSONAL_ACCESS_TOKEN) {
        Write-Warn "GITHUB_PERSONAL_ACCESS_TOKEN이 설정되지 않았습니다."
        Write-Host ""
        Write-Host "  GitHub MCP를 사용하려면 토큰이 필요합니다."
        Write-Host "  토큰 발급: https://github.com/settings/tokens"
        Write-Host ""
        $token = Read-Host "  토큰을 지금 입력하시겠습니까? (입력 또는 n으로 스킵)"
        if ($token -and $token -ne "n") {
            [System.Environment]::SetEnvironmentVariable("GITHUB_PERSONAL_ACCESS_TOKEN", $token, "User")
            $env:GITHUB_PERSONAL_ACCESS_TOKEN = $token
            Write-Ok "GitHub 토큰이 사용자 환경변수에 저장됨"
        } else {
            Write-Warn "나중에 직접 설정하세요:"
            Write-Host '  [System.Environment]::SetEnvironmentVariable("GITHUB_PERSONAL_ACCESS_TOKEN", "ghp_xxx", "User")'
        }
    } else {
        Write-Ok "GITHUB_PERSONAL_ACCESS_TOKEN 설정됨"
    }

    # STEP 8: 검증
    Write-Step 8 $Total "설치 검증 중..."
    Write-Host ""

    $pass = 0
    $totalCheck = 0

    function Test-Item($condition, $name) {
        $script:totalCheck++
        $result = & $condition
        if ($result) {
            Write-Ok $name
            $script:pass++
        } else {
            Write-Fail $name
        }
    }

    Test-Item { Get-Command claude -ErrorAction SilentlyContinue } "Claude Code"
    Test-Item { Get-Command superclaude -ErrorAction SilentlyContinue } "SuperClaude"
    Test-Item { Get-Command uv -ErrorAction SilentlyContinue } "uv"
    Test-Item { Test-Path (Join-Path $ClaudeDir "settings.json") } "Permissions 설정"
    Test-Item { Test-Path (Join-Path $ClaudeDir "settings.local.json") } "Local Permissions"
    Test-Item { Test-Path $ClaudeJson } "MCP 서버 설정"
    Test-Item { Test-Path (Join-Path $ClaudeDir "commands\sc") } "SuperClaude 커맨드"

    Write-Host ""
    Write-Host "========================================"
    Write-Host "  설치 완료! ($pass/$totalCheck 항목 성공)" -ForegroundColor Green
    Write-Host "========================================"
    Write-Host ""
    if (!$env:GITHUB_PERSONAL_ACCESS_TOKEN) {
        Write-Host "  다음 단계:" -ForegroundColor Yellow
        Write-Host "    1. GITHUB_PERSONAL_ACCESS_TOKEN 환경변수 설정"
        Write-Host "    2. claude 명령어로 시작!"
    } else {
        Write-Host "  claude 명령어로 시작하세요!" -ForegroundColor Yellow
    }
    Write-Host ""
}

# =============================================
# 메인
# =============================================
if (!$Action) {
    Write-Host ""
    Write-Host "사용법:"
    Write-Host "  .\setup.ps1 install   새 컴퓨터에 전체 환경 설치" -ForegroundColor Cyan
    Write-Host "  .\setup.ps1 export    현재 설정을 레포로 추출 (업데이트용)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "처음이라면: .\setup.ps1 install"
    Write-Host "설정 바꾼 후: .\setup.ps1 export; git add -A; git commit -m 'update'; git push"
    Write-Host ""
    exit
}

switch ($Action) {
    "export" { Do-Export }
    "install" { Do-Install }
}
