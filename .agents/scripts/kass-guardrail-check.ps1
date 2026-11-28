Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Emit-Decision {
    param(
        [string]$Decision,
        [string]$Reason = ""
    )
    if ([string]::IsNullOrWhiteSpace($Reason)) {
        @{ decision = $Decision } | ConvertTo-Json -Compress
    } else {
        @{ decision = $Decision; reason = $Reason } | ConvertTo-Json -Compress
    }
    exit 0
}

try {
    $rawInput = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($rawInput)) {
        Emit-Decision -Decision "allow"
    }
    $payload = $rawInput | ConvertFrom-Json
} catch {
    Emit-Decision -Decision "allow"
}

$toolName = ""
if ($payload.PSObject.Properties.Name -contains "toolCall" -and $payload.toolCall) {
    $toolName = [string]$payload.toolCall.name
}
$argsObj = if ($payload.toolCall -and ($payload.toolCall.PSObject.Properties.Name -contains "args")) { $payload.toolCall.args } else { $null }
$cwd = if ($payload.PSObject.Properties.Name -contains "cwd" -and $payload.cwd) { [string]$payload.cwd } else { "" }

# 0. FORCE_ASK: Pre-PR Issue Linkage & Conventional Title check on 'gh pr create'
if ($toolName -eq "run_command" -and $argsObj) {
    $cmd = ""
    foreach ($k in @("CommandLine", "commandLine", "command")) {
        if ($argsObj.PSObject.Properties.Name -contains $k -and $argsObj.$k) {
            $cmd = [string]$argsObj.$k
            break
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($cmd) -and ($cmd -match '(?i)(?:\bgh(?:\.exe)?|gh\.exe")\s+pr\s+create\b')) {
        $convPattern = '^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9._-]+\))?!?: .{3,}'
        $issueRefPattern = '(?i)(closes|fixes|resolves|refs)\s+#[0-9]+'

        if ($cmd -match '(?i)(?:\s-t|\s--title)(?:=|\s+)(?:"([^"]+)"|''([^'']+)''|(\S+))') {
            $prTitle = if ($Matches[1]) { $Matches[1] } elseif ($Matches[2]) { $Matches[2] } else { $Matches[3] }
            if ($prTitle.Trim() -notmatch $convPattern) {
                Emit-Decision -Decision "force_ask" -Reason "KASS POLICY WARNING (pr-policy.yml): PR title '$($prTitle.Trim())' violates Conventional Commits (<type>(<scope>): <description>). Approve explicitly only if overriding."
            }
        }

        $bodyText = $null
        if ($cmd -match '(?i)(?:\s-b|\s--body)(?:=|\s+)(?:"([^"]*)"|''([^'']*)''|(\S+))') {
            $bodyText = if ($null -ne $Matches[1]) { $Matches[1] } elseif ($null -ne $Matches[2]) { $Matches[2] } else { $Matches[3] }
        } elseif ($cmd -match '(?i)(?:\s-F|\s--body-file)(?:=|\s+)(?:"([^"]+)"|''([^'']+)''|(\S+))') {
            $bodyFile = if ($Matches[1]) { $Matches[1] } elseif ($Matches[2]) { $Matches[2] } else { $Matches[3] }
            $resolvedBodyFile = if ([System.IO.Path]::IsPathRooted($bodyFile) -or [string]::IsNullOrWhiteSpace($cwd)) { $bodyFile } else { Join-Path $cwd $bodyFile }
            if (Test-Path $resolvedBodyFile) {
                $bodyText = Get-Content -Path $resolvedBodyFile -Raw
            }
        }

        if ($null -eq $bodyText) {
            Emit-Decision -Decision "force_ask" -Reason "KASS POLICY WARNING (pr-policy.yml): 'gh pr create' invoked without --body or --body-file containing a linked GitHub Issue (e.g., 'Closes #12'). Create/verify the Issue first (Skill 05) and fill .github/pull_request_template.md."
        } elseif ($bodyText -notmatch $issueRefPattern) {
            Emit-Decision -Decision "force_ask" -Reason "KASS POLICY WARNING (pr-policy.yml): PR body is missing a linked GitHub Issue reference ('Closes #N', 'Fixes #N', 'Resolves #N', or 'Refs #N'), which will fail CI policy-gates. Approve explicitly only if overriding."
        }
    }

    Emit-Decision -Decision "allow"
}

if ($toolName -notin @("edit_file", "write_file") -or -not $argsObj) {
    Emit-Decision -Decision "allow"
}

$filePath = ""
foreach ($k in @("Path", "TargetFile", "path")) {
    if ($argsObj.PSObject.Properties.Name -contains $k -and $argsObj.$k) {
        $filePath = [string]$argsObj.$k
        break
    }
}
$normalizedPath = $filePath -replace '\\', '/'

$content = ""
foreach ($k in @("Content", "Replacement", "content")) {
    if ($argsObj.PSObject.Properties.Name -contains $k -and $argsObj.$k) {
        $content = [string]$argsObj.$k
        break
    }
}

if ([string]::IsNullOrWhiteSpace($content)) {
    Emit-Decision -Decision "allow"
}

# Skip guardrail scripts, docs/knowledge markdown, and .env.example templates
$isEnvExample = ($normalizedPath -match '\.env\.(example|sample|template)$')
$isDocOrGuard = ($normalizedPath -match '\.md$') -or ($normalizedPath -match 'guardrail-check\.ps1$') -or ($normalizedPath -match 'pr-policy\.yml$')

# 1. HARD DENY: Live secrets / API keys outside .env.example
if (-not $isEnvExample -and ($normalizedPath -notmatch 'guardrail-check\.ps1$')) {
    $secretPatterns = @(
        @{ Label = "Resend live API key (re_...)"; Regex = '\bre_[A-Za-z0-9]{20,}\b' },
        @{ Label = "Supabase personal access token (sbp_...)"; Regex = '\bsbp_[A-Za-z0-9]{20,}\b' },
        @{ Label = "GitHub personal access token (ghp_...)"; Regex = '\bghp_[A-Za-z0-9]{20,}\b' },
        @{ Label = "Private key block"; Regex = '-----BEGIN (RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----' },
        @{ Label = "Hardcoded JWT / Supabase key"; Regex = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9\.[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}' }
    )
    foreach ($sp in $secretPatterns) {
        if ($content -match $sp.Regex) {
            Emit-Decision -Decision "deny" -Reason "SECURITY BLOCK (Project Kass): Detected $($sp.Label) in '$filePath'. Use environment variables and keep only placeholders in .env.example."
        }
    }
}

if ($isDocOrGuard) {
    Emit-Decision -Decision "allow"
}

# 2. FORCE_ASK (Interactive Override): ADR 004 Guardrail #3 — Never cache /qr permanently (no HTTP 301)
if ($normalizedPath -match '(^|/)qr(/|$)' -or $normalizedPath -match 'qr.*route\.(ts|js)$') {
    if ($content -match '\b301\b' -or $content -match 'permanent\s*:\s*true' -or $content -match 'permanentRedirect\s*\(') {
        Emit-Decision -Decision "force_ask" -Reason "KASS GUARDRAIL WARNING (ADR 004): Detected HTTP 301 / permanent redirect in '$filePath'. /qr MUST use HTTP 307 Temporary Redirect with Cache-Control: no-store so printed business cards can always be repointed. Approve explicitly only if overriding intentionally."
    }
}

# 3. FORCE_ASK (Interactive Override): ADR 003 / 006 Guardrail #1 — Metadata-Only Supabase (no Storage uploads)
if ($content -match '(?i)(supabase\.storage\.from\s*\(|\.storage\.from\s*\([^)]+\)\s*\.\s*upload\s*\()') {
    Emit-Decision -Decision "force_ask" -Reason "KASS GUARDRAIL WARNING (ADR 006): Detected Supabase Storage usage in '$filePath'. Project Kass enforces Metadata-Only Supabase (store architectural PDFs/CAD/images in Sanity CDN or external Google Drive/Dropbox links, never Supabase Storage). Approve explicitly only if overriding intentionally."
}

Emit-Decision -Decision "allow"
