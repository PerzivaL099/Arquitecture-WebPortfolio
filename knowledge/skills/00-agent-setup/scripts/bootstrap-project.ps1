[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectPath,

    [Parameter(Mandatory = $false)]
    [string]$ProjectName = "",

    [Parameter(Mandatory = $false)]
    [string]$StackSummary = "Tech-stack agnostic (update with project stack)",

    [switch]$SkipGitHooks,
    [switch]$SkipGitHubTemplates,
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Utf8LfFile {
    param(
        [string]$Path,
        [string]$Content
    )
    $parent = Split-Path -Parent $Path
    if (-not (Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    $normalized = $Content -replace "`r`n", "`n"
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $normalized, $utf8NoBom)
}

$SkillRoot = Split-Path -Parent $PSScriptRoot
$SkillsParent = Split-Path -Parent $SkillRoot
$BrainRoot = Split-Path -Parent $SkillsParent
$TemplatesDir = Join-Path $SkillRoot "templates"

if (-not (Test-Path $ProjectPath)) {
    New-Item -ItemType Directory -Path $ProjectPath -Force | Out-Null
}
$ResolvedProject = (Resolve-Path $ProjectPath).Path
if ([string]::IsNullOrWhiteSpace($ProjectName)) {
    $ProjectName = Split-Path -Leaf $ResolvedProject
}

Write-Host "==> Bootstrapping AI SDLC Knowledge & Gates for '$ProjectName' at $ResolvedProject"
Write-Host "    Source brain: $BrainRoot"

# 1. Create knowledge/ structure
$KnowledgeRoot = Join-Path $ResolvedProject "knowledge"
$KnowledgePolicies = Join-Path $KnowledgeRoot "policies"
$KnowledgeSkills = Join-Path $KnowledgeRoot "skills"
$KnowledgeChecklists = Join-Path $KnowledgeRoot "checklists"

foreach ($dir in @($KnowledgeRoot, $KnowledgePolicies, $KnowledgeSkills, $KnowledgeChecklists)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

# Copy policies (supports both Desktop agent_brain root and installed plugin policies/ or rules/)
$PolicySources = @(
    @{ Name = "GEMINI.md"; Candidates = @(
        (Join-Path $BrainRoot "policies\GEMINI.md"),
        (Join-Path $BrainRoot "GEMINI.md"),
        (Join-Path $BrainRoot "rules\GEMINI.md")
    )},
    @{ Name = "AGENTS.md"; Candidates = @(
        (Join-Path $BrainRoot "policies\AGENTS.md"),
        (Join-Path $BrainRoot "AGENTS.md"),
        (Join-Path $BrainRoot "rules\AGENTS.md")
    )}
)

foreach ($p in $PolicySources) {
    $found = $p.Candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($found) {
        Copy-Item -Path $found -Destination (Join-Path $KnowledgePolicies $p.Name) -Force
    }
}

# Copy all skills
$SourceSkillsDir = Join-Path $BrainRoot "skills"
if (Test-Path $SourceSkillsDir) {
    Get-ChildItem -Path $SourceSkillsDir -Directory | ForEach-Object {
        $destSkill = Join-Path $KnowledgeSkills $_.Name
        if (Test-Path $destSkill) {
            Remove-Item -Path $destSkill -Recurse -Force
        }
        Copy-Item -Path $_.FullName -Destination $destSkill -Recurse -Force
    }
}

# Copy all checklists
$SourceChecklistsDir = Join-Path $BrainRoot "checklists"
if (Test-Path $SourceChecklistsDir) {
    Get-ChildItem -Path $SourceChecklistsDir -File | ForEach-Object {
        Copy-Item -Path $_.FullName -Destination (Join-Path $KnowledgeChecklists $_.Name) -Force
    }
}

# Scaffold knowledge/README.md
$KnowledgeReadmePath = Join-Path $KnowledgeRoot "README.md"
if ($Force -or -not (Test-Path $KnowledgeReadmePath) -or ((Get-Item $KnowledgeReadmePath).Length -eq 0)) {
    $readmeTemplate = Get-Content -Path (Join-Path $TemplatesDir "knowledge-readme-template.md") -Raw
    $renderedReadme = $readmeTemplate.Replace("[PROJECT_NAME]", $ProjectName).Replace("[STACK_SUMMARY]", $StackSummary)
    Write-Utf8LfFile -Path $KnowledgeReadmePath -Content $renderedReadme
}

# Scaffold knowledge/SDLC-LIFECYCLE.md
$LifecycleTemplatePath = Join-Path $TemplatesDir "sdlc-lifecycle-template.md"
$KnowledgeLifecyclePath = Join-Path $KnowledgeRoot "SDLC-LIFECYCLE.md"
if ((Test-Path $LifecycleTemplatePath) -and ($Force -or -not (Test-Path $KnowledgeLifecyclePath) -or ((Get-Item $KnowledgeLifecyclePath).Length -eq 0))) {
    $lifecycleTemplate = Get-Content -Path $LifecycleTemplatePath -Raw
    $renderedLifecycle = $lifecycleTemplate.Replace("[PROJECT_NAME]", $ProjectName).Replace("[STACK_SUMMARY]", $StackSummary)
    Write-Utf8LfFile -Path $KnowledgeLifecyclePath -Content $renderedLifecycle
}

# Copy global SDLC brain CHANGELOG.md -> knowledge/SDLC-CHANGELOG.md
$BrainChangelogCandidates = @(
    (Join-Path $BrainRoot "CHANGELOG.md"),
    (Join-Path $BrainRoot "policies\CHANGELOG.md")
)
$BrainChangelogSrc = $BrainChangelogCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($BrainChangelogSrc) {
    Copy-Item -Path $BrainChangelogSrc -Destination (Join-Path $KnowledgeRoot "SDLC-CHANGELOG.md") -Force
}

# 2. Scaffold root GEMINI.md if missing or empty (or -Force)
$ProjectGeminiPath = Join-Path $ResolvedProject "GEMINI.md"
if ($Force -or -not (Test-Path $ProjectGeminiPath) -or ((Get-Item $ProjectGeminiPath).Length -eq 0)) {
    $geminiTemplate = Get-Content -Path (Join-Path $TemplatesDir "project-gemini-template.md") -Raw
    $renderedGemini = $geminiTemplate.Replace("[PROJECT_NAME]", $ProjectName).Replace("[STACK_SUMMARY]", $StackSummary)
    Write-Utf8LfFile -Path $ProjectGeminiPath -Content $renderedGemini
}

# Scaffold root CHANGELOG.md if missing
$ProjectChangelogPath = Join-Path $ResolvedProject "CHANGELOG.md"
if (-not (Test-Path $ProjectChangelogPath)) {
    $today = Get-Date -Format "yyyy-MM-dd"
    $changelogStub = @"
# Changelog — $ProjectName

> Tracks all system-wide upgrades, feature additions, architectural changes (ADRs), and governance modifications.
> Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Bootstrapped AI SDLC governance (`knowledge/`, `GEMINI.md`, `.githooks/`, `.github/workflows/pr-policy.yml`) on $today.
"@
    Write-Utf8LfFile -Path $ProjectChangelogPath -Content $changelogStub
}

# 3. Repo-native Git hooks (.githooks/)
if (-not $SkipGitHooks) {
    $GitHooksDir = Join-Path $ResolvedProject ".githooks"
    New-Item -ItemType Directory -Path $GitHooksDir -Force | Out-Null

    $preCommitContent = @'
#!/usr/bin/env sh
# Enforced by agent-sdlc-brain (00-agent-setup)

branch=$(git symbolic-ref --short HEAD 2>/dev/null || echo "")

if [ "$branch" = "main" ] || [ "$branch" = "master" ]; then
  if [ "$ALLOW_MAIN_COMMIT" != "1" ]; then
    echo "POLICY BLOCK: Direct commits to '$branch' are blocked by SDLC policy."
    echo "  -> Create a feature branch: git checkout -b feat/<issue-number>-<short-description>"
    echo "  -> Intentional override (bootstrap/emergency only): ALLOW_MAIN_COMMIT=1 git commit ..."
    exit 1
  fi
fi

# Prevent staging .env files (excluding .env.example / .env.sample / .env.template)
staged_env=$(git diff --cached --name-only | grep -E '(^|/)\.env(\..+)?$' | grep -vE '\.env\.(example|sample|template)$' || true)
if [ -n "$staged_env" ]; then
  echo "SECURITY BLOCK: Refusing to commit environment secret file(s):"
  echo "$staged_env"
  exit 1
fi

exit 0
'@

    $commitMsgContent = @'
#!/usr/bin/env sh
# Enforced by agent-sdlc-brain (00-agent-setup)

commit_msg_file="$1"
first_line=$(head -n 1 "$commit_msg_file" | tr -d '\r')

# Allow Git-generated merge/revert commits
if echo "$first_line" | grep -qE '^(Merge |Revert ")'; then
  exit 0
fi

pattern='^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9._-]+\))?!?: .{3,}'

if ! echo "$first_line" | grep -qE "$pattern"; then
  echo "POLICY BLOCK: Commit message must follow Conventional Commits."
  echo "  Received: $first_line"
  echo "  Expected: <type>(<scope>): <description>"
  echo "  Types:    feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert"
  echo "  Example:  feat(auth): add session refresh endpoint"
  exit 1
fi

exit 0
'@

    Write-Utf8LfFile -Path (Join-Path $GitHooksDir "pre-commit") -Content $preCommitContent
    Write-Utf8LfFile -Path (Join-Path $GitHooksDir "commit-msg") -Content $commitMsgContent

    if (Test-Path (Join-Path $ResolvedProject ".git")) {
        git -C $ResolvedProject config core.hooksPath .githooks
        Write-Host "    Configured git core.hooksPath = .githooks"
    }
}

# 4. GitHub Templates & PR Policy Workflow (.github/)
if (-not $SkipGitHubTemplates) {
    $GitHubDir = Join-Path $ResolvedProject ".github"
    $IssueTemplatesDir = Join-Path $GitHubDir "ISSUE_TEMPLATE"
    $WorkflowsDir = Join-Path $GitHubDir "workflows"
    foreach ($d in @($GitHubDir, $IssueTemplatesDir, $WorkflowsDir)) {
        New-Item -ItemType Directory -Path $d -Force | Out-Null
    }

    $PrTemplateDest = Join-Path $GitHubDir "pull_request_template.md"
    if ($Force -or -not (Test-Path $PrTemplateDest)) {
        $srcPr = Join-Path $BrainRoot "skills\08-code-review\templates\pull-request-template.md"
        if (Test-Path $srcPr) {
            Copy-Item -Path $srcPr -Destination $PrTemplateDest -Force
        }
    }

    $FeatTemplateDest = Join-Path $IssueTemplatesDir "feature_request.md"
    if ($Force -or -not (Test-Path $FeatTemplateDest)) {
        $srcFeat = Join-Path $BrainRoot "skills\05-ticket-management\templates\feature-ticket.md"
        $featBody = if (Test-Path $srcFeat) { Get-Content -Path $srcFeat -Raw } else { "## Overview`n" }
        $featFull = @"
---
name: Feature Request
about: Propose a new feature or capability following SDLC requirements
title: "feat: "
labels: ["type: feature", "status: needs-design"]
assignees: ''
---

$featBody
"@
        Write-Utf8LfFile -Path $FeatTemplateDest -Content $featFull
    }

    $BugTemplateDest = Join-Path $IssueTemplatesDir "bug_report.md"
    if ($Force -or -not (Test-Path $BugTemplateDest)) {
        $srcBug = Join-Path $BrainRoot "skills\05-ticket-management\templates\bug-ticket.md"
        $bugBody = if (Test-Path $srcBug) { Get-Content -Path $srcBug -Raw } else { "## Bug Description`n" }
        $bugFull = @"
---
name: Bug Report
about: Report a reproducible defect with root cause and regression test context
title: "fix: "
labels: ["type: bug"]
assignees: ''
---

$bugBody
"@
        Write-Utf8LfFile -Path $BugTemplateDest -Content $bugFull
    }

    $PrWorkflowDest = Join-Path $WorkflowsDir "pr-policy.yml"
    if ($Force -or -not (Test-Path $PrWorkflowDest)) {
        $prWorkflow = @'
name: SDLC PR Policy Check

on:
  pull_request:
    types: [opened, edited, synchronize, reopened]

jobs:
  policy-gates:
    runs-on: ubuntu-latest
    steps:
      - name: Validate Conventional Commit PR Title
        env:
          PR_TITLE: ${{ github.event.pull_request.title }}
        run: |
          if ! echo "$PR_TITLE" | grep -qE '^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9._-]+\))?!?: .{3,}'; then
            echo "::error::PR title must follow Conventional Commits: <type>(<scope>): <description>"
            echo "Received: $PR_TITLE"
            exit 1
          fi

      - name: Validate Linked GitHub Issue Reference
        env:
          PR_BODY: ${{ github.event.pull_request.body }}
        run: |
          if ! echo "$PR_BODY" | grep -qiE '(closes|fixes|resolves|refs)[[:space:]]+#[0-9]+'; then
            echo "::error::PR description must reference a GitHub Issue (e.g., 'Closes #12' or 'Refs #12')."
            exit 1
          fi
'@
        Write-Utf8LfFile -Path $PrWorkflowDest -Content $prWorkflow
    }
}

$skillCount = (Get-ChildItem -Path $KnowledgeSkills -Directory).Count
$checklistCount = (Get-ChildItem -Path $KnowledgeChecklists -File).Count
$policyCount = (Get-ChildItem -Path $KnowledgePolicies -File).Count

Write-Host "==> Done! Scaffolded:"
Write-Host "    - knowledge/README.md"
Write-Host "    - knowledge/policies/   ($policyCount files)"
Write-Host "    - knowledge/skills/     ($skillCount skills)"
Write-Host "    - knowledge/checklists/ ($checklistCount checklists)"
if (-not $SkipGitHooks) { Write-Host "    - .githooks/            (pre-commit, commit-msg)" }
if (-not $SkipGitHubTemplates) { Write-Host "    - .github/              (PR template, Issue templates, pr-policy.yml)" }
