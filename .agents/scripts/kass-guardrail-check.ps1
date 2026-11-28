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
