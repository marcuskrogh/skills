# Validate SKILL.md files and CONCEPT_*.md files in this repo.
# Usage: .\scripts\validate-skills.ps1

$ErrorActionPreference = "Stop"

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$SkillsDir = Join-Path $RepoRoot "skills"
$ConceptsDir = Join-Path $SkillsDir "concepts"
$errors = 0

if (-not (Test-Path $SkillsDir)) {
    Write-Error "Skills directory not found: $SkillsDir"
}

function Test-SkillFrontmatter {
    param([string]$Path)

    $content = Get-Content -Path $Path -Raw
    if ($content -notmatch '(?s)^---\s*\r?\n(.*?)\r?\n---') {
        Write-Host "FAIL: Missing YAML frontmatter - $Path"
        return $false
    }

    $yaml = $Matches[1]
    $ok = $true

    if ($yaml -notmatch '(?m)^name:\s*(.+)$') {
        Write-Host "FAIL: Missing name field - $Path"
        $ok = $false
    } else {
        $name = $Matches[1].Trim().Trim('"').Trim("'")
        if ($name -notmatch '^[a-z0-9-]+$') {
            Write-Host "FAIL: Invalid name '$name' - $Path"
            $ok = $false
        }
        $folder = Split-Path (Split-Path $Path -Parent) -Leaf
        if ($name -ne $folder) {
            Write-Host "FAIL: name '$name' does not match folder '$folder' - $Path"
            $ok = $false
        }
    }

    if ($yaml -notmatch '(?m)^description:\s*(.+)$') {
        Write-Host "FAIL: Missing description field - $Path"
        $ok = $false
    }

    $lines = (Get-Content -Path $Path).Count
    if ($lines -gt 500) {
        Write-Host "WARN: SKILL.md exceeds 500 lines ($lines) - $Path"
    }

    if ($ok) {
        Write-Host "OK: $Path"
    }
    return $ok
}

Get-ChildItem -Path $SkillsDir -Recurse -Filter "SKILL.md" | ForEach-Object {
    $parentName = Split-Path $_.DirectoryName -Leaf
    if ($parentName -eq "concepts") {
        Write-Host "FAIL: concepts/ must not contain SKILL.md - $($_.FullName)"
        $script:errors++
        return
    }
    if (-not (Test-SkillFrontmatter -Path $_.FullName)) {
        $script:errors++
    }
}

if (-not (Test-Path $ConceptsDir)) {
    Write-Host "FAIL: Missing concepts directory: $ConceptsDir"
    $script:errors++
} else {
    $conceptFiles = Get-ChildItem -Path $ConceptsDir -File -Filter "CONCEPT_*.md"
    if ($conceptFiles.Count -eq 0) {
        Write-Host "FAIL: No CONCEPT_*.md files in $ConceptsDir"
        $script:errors++
    }
    foreach ($cf in $conceptFiles) {
        if ($cf.Name -notmatch '^CONCEPT_[A-Z0-9_]+\.md$') {
            Write-Host "FAIL: Invalid concept filename '$($cf.Name)' (expected CONCEPT_<NAME>.md)"
            $script:errors++
        } else {
            Write-Host "OK: $($cf.FullName)"
        }
    }
    # Disclosed reference files (e.g. PLATFORM-CATALOGS.md) are allowed beside CONCEPT_*.md
    Get-ChildItem -Path $ConceptsDir -File | Where-Object {
        $_.Name -notlike "CONCEPT_*.md" -and $_.Name -ne "README.md" -and $_.Extension -ne ".md"
    } | ForEach-Object {
        Write-Host "WARN: unexpected file in concepts/: $($_.Name)"
    }
    Get-ChildItem -Path $ConceptsDir -File -Filter "*.md" | Where-Object {
        $_.Name -notlike "CONCEPT_*.md" -and $_.Name -ne "README.md"
    } | ForEach-Object {
        Write-Host "OK: disclosed concept reference $($_.FullName)"
    }

    # Cursor platform file must stay a closed Composer + Grok allowlist.
    $cursorPlatform = Join-Path (Join-Path $ConceptsDir "platforms") "cursor.md"
    if (-not (Test-Path $cursorPlatform)) {
        Write-Host "FAIL: Missing Cursor platform catalog: $cursorPlatform"
        $script:errors++
    } else {
        $cursorText = Get-Content -Path $cursorPlatform -Raw
        $slugMatches = [regex]::Matches($cursorText, '`([a-z0-9][a-z0-9._-]*)`')
        $allowed = @(
            'composer-2.5',
            'cursor-grok-4.6-high'
        )
        $illegal = @()
        foreach ($m in $slugMatches) {
            $slug = $m.Groups[1].Value
            # Skip non-model backticks (file paths, short tokens)
            if ($slug -notmatch '^(composer|cursor-grok|claude|gpt|kimi|fable|opus|sonnet|haiku|gemini|llama|qwen|minimax|deepseek|glm|grok)') {
                continue
            }
            # Prefix stems in prose (`composer-`, `cursor-grok-`) are not prefer slugs.
            if ($slug -match '-$') { continue }
            if ($slug -match '-fast$' -or $slug -notin $allowed) {
                $illegal += $slug
            }
        }
        if ($illegal.Count -gt 0) {
            $uniq = $illegal | Select-Object -Unique
            Write-Host "FAIL: Cursor platform catalog has off-allowlist model slug(s): $($uniq -join ', ')"
            $script:errors++
        } else {
            Write-Host "OK: Cursor platform allowlist (Composer + Grok only)"
        }
        foreach ($need in $allowed) {
            $wrapped = '`' + $need + '`'
            if ($cursorText.IndexOf($wrapped) -lt 0) {
                Write-Host "FAIL: Cursor platform catalog missing required slug $wrapped"
                $script:errors++
            }
        }
        $missingTypes = @()
        foreach ($needType in @('computerUse', 'videoReview')) {
            if ($cursorText.IndexOf($needType) -lt 0) {
                $missingTypes += $needType
                Write-Host "FAIL: Cursor platform catalog must name Task type $needType (catalog-closed for specialized spawns)"
                $script:errors++
            }
        }
        if ($missingTypes.Count -eq 0) {
            Write-Host "OK: Cursor platform names computerUse and videoReview"
        }
        $cursorNeedles = @(
            @{ Needle = 'Mobile'; Label = 'Mobile in Cursor detection' },
            @{ Needle = 'inherit'; Label = 'inherit forbidden on Cursor' },
            @{ Needle = 'incomplete'; Label = 'incomplete enum stays Cursor' }
        )
        foreach ($need in $cursorNeedles) {
            if ($cursorText.IndexOf($need.Needle) -lt 0) {
                Write-Host "FAIL: Cursor platform catalog must contain '$($need.Needle)' ($($need.Label))"
                $script:errors++
            } else {
                Write-Host "OK: Cursor platform $($need.Label)"
            }
        }
    }

    # Claude Code platform file must stay a closed subscription allowlist.
    $claudePlatform = Join-Path (Join-Path $ConceptsDir "platforms") "claude-code.md"
    if (-not (Test-Path $claudePlatform)) {
        Write-Host "FAIL: Missing Claude Code platform catalog: $claudePlatform"
        $script:errors++
    } else {
        $claudeText = Get-Content -Path $claudePlatform -Raw
        $claudeAllowed = @(
            'claude-opus-5-6',
            'claude-sonnet-5-6',
            'claude-opus-5-5',
            'claude-sonnet-5-5',
            'claude-opus-5',
            'claude-sonnet-5',
            'opus',
            'sonnet'
        )
        $claudeSlugMatches = [regex]::Matches($claudeText, '`([a-z0-9][a-z0-9._-]*)`')
        $claudeIllegal = @()
        foreach ($m in $claudeSlugMatches) {
            $slug = $m.Groups[1].Value
            if ($slug -notmatch '^(claude|opus|sonnet|fable|haiku)') {
                continue
            }
            # The forbid sentence must name these. Table checks still ban them as rows.
            if ($slug -in @('fable', 'haiku')) { continue }
            if ($slug -match '^(fable|haiku)' -or $slug -notin $claudeAllowed) {
                $claudeIllegal += $slug
            }
        }
        if ($claudeIllegal.Count -gt 0) {
            $uniq = $claudeIllegal | Select-Object -Unique
            Write-Host "FAIL: Claude Code platform catalog has off-allowlist model slug(s): $($uniq -join ', ')"
            $script:errors++
        } else {
            Write-Host "OK: Claude Code platform allowlist (subscription Anthropic only)"
        }
        foreach ($need in @('inherit', 'Never omit', 'subscription')) {
            if ($claudeText.IndexOf($need) -lt 0) {
                Write-Host "FAIL: Claude Code platform catalog must contain '$need'"
                $script:errors++
            } else {
                Write-Host "OK: Claude Code platform catalog names $need"
            }
        }
    }

    foreach ($spawnPlatform in @('codex.md', 'github-copilot.md')) {
        $spawnPath = Join-Path (Join-Path $ConceptsDir "platforms") $spawnPlatform
        if (-not (Test-Path $spawnPath)) {
            Write-Host "FAIL: Missing platform catalog: $spawnPath"
            $script:errors++
            continue
        }
        $spawnText = Get-Content -Path $spawnPath -Raw
        foreach ($need in @('Never omit', 'inherit')) {
            if ($spawnText.IndexOf($need) -lt 0) {
                Write-Host "FAIL: $spawnPlatform must forbid omit/inherit on spawns"
                $script:errors++
            } else {
                Write-Host "OK: $spawnPlatform forbids omit/inherit"
            }
        }
    }

    $catalogIndex = Join-Path $ConceptsDir "PLATFORM-CATALOGS.md"
    if (-not (Test-Path $catalogIndex)) {
        Write-Host "FAIL: Missing platform catalog index: $catalogIndex"
        $script:errors++
    } else {
        $indexText = Get-Content -Path $catalogIndex -Raw
        if ($indexText -match 'use General when unknown or incomplete') {
            Write-Host "FAIL: PLATFORM-CATALOGS.md must not fall through to General when the Task enum is incomplete"
            $script:errors++
        } else {
            Write-Host "OK: PLATFORM-CATALOGS.md does not treat incomplete enum as General"
        }
        foreach ($need in @('Mobile', 'inherit', 'Claude Code subscription', 'Codex and Copilot explicit model')) {
            if ($indexText.IndexOf($need) -lt 0) {
                Write-Host "FAIL: PLATFORM-CATALOGS.md must contain '$need' (spawn contract)"
                $script:errors++
            } else {
                Write-Host "OK: PLATFORM-CATALOGS.md names $need"
            }
        }
    }
}

function Get-PointerText {
    param([string]$Path)

    $item = Get-Item -Path $Path -Force
    if ($item.LinkType) {
        $target = $item.Target
        if ($target -is [array]) { $target = $target[0] }
        if (-not [IO.Path]::IsPathRooted($target)) {
            $target = Join-Path (Split-Path $Path -Parent) $target
        }
        return Get-Content -Path $target -Raw
    }

    $raw = Get-Content -Path $Path -Raw
    $trimmed = $raw.Trim()
    if ($trimmed -match '^(AGENTS\.md|CLAUDE\.md)$') {
        $target = Join-Path (Split-Path $Path -Parent) $trimmed
        if (Test-Path $target) {
            return Get-Content -Path $target -Raw
        }
    }
    return $raw
}

# Always-on Cursor pointers must name computerUse / videoReview so sandbox
# inspect spawns stay catalog-closed even before skills load, and must name
# Mobile / inherit / composer-2.5 so Cloud-from-Mobile cannot pick picker models.
$pointerFiles = @(
    (Join-Path $RepoRoot "AGENTS.md"),
    (Join-Path $RepoRoot "CLAUDE.md"),
    (Join-Path $RepoRoot (Join-Path ".cursor" (Join-Path "rules" "github-skills.mdc"))),
    (Join-Path $RepoRoot (Join-Path "templates" (Join-Path "agent-install" "AGENTS.md"))),
    (Join-Path $RepoRoot (Join-Path "templates" (Join-Path "agent-install" "AGENTS.block.md"))),
    (Join-Path $RepoRoot (Join-Path "templates" (Join-Path "agent-install" "github-skills.mdc")))
)
foreach ($pf in $pointerFiles) {
    if (-not (Test-Path $pf)) {
        Write-Host "FAIL: Missing always-on Cursor pointer file: $pf"
        $script:errors++
        continue
    }
    $pointerText = Get-PointerText -Path $pf
    $pointerOk = $true
    foreach ($needType in @('computerUse', 'videoReview')) {
        if ($pointerText.IndexOf($needType) -lt 0) {
            Write-Host "FAIL: $pf must name Task type $needType"
            $script:errors++
            $pointerOk = $false
        }
    }
    foreach ($need in @('Mobile', 'inherit', 'composer-2.5', 'cursor-grok-4.6-high')) {
        if ($pointerText.IndexOf($need) -lt 0) {
            Write-Host "FAIL: $pf must contain '$need' (Cursor first-party spawn on Mobile / enum remap)"
            $script:errors++
            $pointerOk = $false
        }
    }
    if ($pointerText.IndexOf('grok-4.7-high') -ge 0) {
        Write-Host "FAIL: $pf must not pin grok-4.7-high (bare grok-* is not provably first-party)"
        $script:errors++
        $pointerOk = $false
    }
    if ($pointerOk) {
        Write-Host "OK: $pf names computerUse, videoReview, Mobile, inherit, composer-2.5, and cursor-grok-4.6-high"
    }
    foreach ($langNeed in @('CONCEPT_LANGUAGE', 'LANGUAGE-PHRASES', 'LANGUAGE-HUMANIZER', 'GeneralProcessSimulator', 'harness')) {
        if ($pointerText.IndexOf($langNeed) -lt 0) {
            Write-Host "FAIL: $pf must contain '$langNeed' (always-on language extract)"
            $script:errors++
            $pointerOk = $false
        }
    }
    if ($pointerText.IndexOf('CONCEPT_LANGUAGE') -ge 0 -and $pointerText.IndexOf('LANGUAGE-PHRASES') -ge 0 -and $pointerText.IndexOf('LANGUAGE-HUMANIZER') -ge 0) {
        Write-Host "OK: $pf names CONCEPT_LANGUAGE, LANGUAGE-PHRASES, and LANGUAGE-HUMANIZER"
    }
    foreach ($closeNeed in @('## Next', 'does not approve the plan')) {
        if ($pointerText.IndexOf($closeNeed) -lt 0) {
            Write-Host "FAIL: $pf must contain '$closeNeed' (alignment interview + Next close)"
            $script:errors++
        }
    }
    if ($pointerText.IndexOf('## Next') -ge 0 -and $pointerText.IndexOf('does not approve the plan') -ge 0) {
        Write-Host "OK: $pf keeps the alignment interview and ## Next close"
    }
}

$alignmentConcept = Join-Path $ConceptsDir "CONCEPT_ALIGNMENT.md"
if (-not (Test-Path $alignmentConcept)) {
    Write-Host "FAIL: Missing CONCEPT_ALIGNMENT.md"
    $script:errors++
} else {
    $alignmentText = Get-Content -Path $alignmentConcept -Raw
    foreach ($need in @('Shallow stays open', 'Opening names the subject', 'First turn waits', 'Close with the user')) {
        if ($alignmentText.IndexOf($need) -lt 0) {
            Write-Host "FAIL: CONCEPT_ALIGNMENT.md must contain '$need'"
            $script:errors++
        }
    }
    if ($alignmentText.IndexOf('on invoke') -ge 0 -and $alignmentText -match 'Rich \(user already answered') {
        Write-Host "FAIL: CONCEPT_ALIGNMENT.md still treats the invoke as a rich answer"
        $script:errors++
    } else {
        Write-Host "OK: CONCEPT_ALIGNMENT.md keeps shallow openings open"
    }
}

$definitionConcept = Join-Path $ConceptsDir "CONCEPT_DEFINITION.md"
if (Test-Path $definitionConcept) {
    $definitionText = Get-Content -Path $definitionConcept -Raw
    if ($definitionText.IndexOf('confirm gaps only when already implementation-ready') -ge 0) {
        Write-Host "FAIL: CONCEPT_DEFINITION.md still treats a description as implementation-ready"
        $script:errors++
    } elseif ($definitionText.IndexOf('A short opening is not implementation-ready') -lt 0) {
        Write-Host "FAIL: CONCEPT_DEFINITION.md must say a short opening is not implementation-ready"
        $script:errors++
    } else {
        Write-Host "OK: CONCEPT_DEFINITION.md refuses a short opening as implementation-ready"
    }
}

$handoffRef = Join-Path $RepoRoot (Join-Path "skills" (Join-Path "workflow" "handoff.md"))
if (-not (Test-Path $handoffRef)) {
    Write-Host "FAIL: Missing workflow/handoff.md"
    $script:errors++
} else {
    $handoffText = Get-Content -Path $handoffRef -Raw
    foreach ($need in @('## Reply close', 'open alignment', '## Next')) {
        if ($handoffText.IndexOf($need) -lt 0) {
            Write-Host "FAIL: workflow/handoff.md must contain '$need'"
            $script:errors++
        }
    }
    if ($handoffText.IndexOf('## Reply close') -ge 0) {
        Write-Host "OK: workflow/handoff.md requires the Next reply close"
    }
}

$workflowsSkill = Join-Path $RepoRoot (Join-Path "skills" (Join-Path "workflows" "SKILL.md"))
if (Test-Path $workflowsSkill) {
    $workflowsText = Get-Content -Path $workflowsSkill -Raw
    foreach ($need in @('does not approve the plan', '## Next', 'Interview before build')) {
        if ($workflowsText.IndexOf($need) -lt 0) {
            Write-Host "FAIL: workflows/SKILL.md must contain '$need'"
            $script:errors++
        }
    }
    if ($workflowsText.IndexOf('no remaining definition forks') -ge 0) {
        Write-Host "FAIL: workflows/SKILL.md still allows skipping alignment when no forks are declared"
        $script:errors++
    }
}

$defineSkill = Join-Path $RepoRoot (Join-Path "skills" (Join-Path "define" "SKILL.md"))
if (Test-Path $defineSkill) {
    $defineText = Get-Content -Path $defineSkill -Raw
    if ($defineText.IndexOf('no remaining definition forks') -ge 0) {
        Write-Host "FAIL: define/SKILL.md still skips alignment when no forks are declared"
        $script:errors++
    } elseif ($defineText.IndexOf('does not approve the plan') -lt 0) {
        Write-Host "FAIL: define/SKILL.md description must say a short description does not approve the plan"
        $script:errors++
    } else {
        Write-Host "OK: define/SKILL.md interviews before the plan is approved"
    }
}

$installScript = Join-Path $RepoRoot (Join-Path "scripts" "install-from-git.sh")
if (Test-Path $installScript) {
    $installText = Get-Content -Path $installScript -Raw
    foreach ($need in @('## Next', 'does not approve the plan')) {
        if ($installText.IndexOf($need) -lt 0) {
            Write-Host "FAIL: scripts/install-from-git.sh fallback must contain '$need'"
            $script:errors++
        }
    }
}

$phrasesRef = Join-Path $ConceptsDir "LANGUAGE-PHRASES.md"
if (-not (Test-Path $phrasesRef)) {
    Write-Host "FAIL: Missing language phrase catalog: $phrasesRef"
    $script:errors++
} else {
    Write-Host "OK: LANGUAGE-PHRASES.md"
}

$humanizerRef = Join-Path $ConceptsDir "LANGUAGE-HUMANIZER.md"
if (-not (Test-Path $humanizerRef)) {
    Write-Host "FAIL: Missing language humanizer catalog: $humanizerRef"
    $script:errors++
} else {
    Write-Host "OK: LANGUAGE-HUMANIZER.md"
}

$globalLangFiles = @(
    (Join-Path $RepoRoot (Join-Path "templates" (Join-Path "agent-install" "global-CLAUDE.block.md"))),
    (Join-Path $RepoRoot (Join-Path "templates" (Join-Path "agent-install" "global-cursor-language.mdc")))
)
foreach ($gf in $globalLangFiles) {
    if (-not (Test-Path $gf)) {
        Write-Host "FAIL: Missing global language pointer: $gf"
        $script:errors++
        continue
    }
    $gText = Get-Content -Path $gf -Raw
    $gOk = $true
    foreach ($langNeed in @('CONCEPT_LANGUAGE', 'LANGUAGE-PHRASES', 'LANGUAGE-HUMANIZER', 'GeneralProcessSimulator', 'harness')) {
        if ($gText.IndexOf($langNeed) -lt 0) {
            Write-Host "FAIL: $gf must contain '$langNeed'"
            $script:errors++
            $gOk = $false
        }
    }
    if ($gf -match 'global-CLAUDE\.block\.md$') {
        foreach ($spawnNeed in @('claude-opus-5-6', 'claude-sonnet-5-6', 'inherit', 'CONCEPT_DELEGATION', 'claude-code.md')) {
            if ($gText.IndexOf($spawnNeed) -lt 0) {
                Write-Host "FAIL: $gf must contain '$spawnNeed' (Claude Code spawn contract)"
                $script:errors++
                $gOk = $false
            }
        }
    }
    if ($gOk) {
        if ($gf -match 'global-CLAUDE\.block\.md$') {
            Write-Host "OK: $gf Claude Code spawn + language extract"
        } else {
            Write-Host "OK: $gf language extract"
        }
    }
}

$pluginJson = Join-Path $RepoRoot ".claude-plugin\plugin.json"
if (Test-Path $pluginJson) {
    $plugin = Get-Content $pluginJson -Raw | ConvertFrom-Json
    $declared = @($plugin.skills)
    $onDisk = Get-ChildItem -Path $SkillsDir -Directory | Where-Object {
        $_.Name -ne "concepts" -and (Test-Path (Join-Path $_.FullName "SKILL.md"))
    } | ForEach-Object { "./skills/$($_.Name)" }

    foreach ($path in $declared) {
        $abs = Join-Path $RepoRoot ($path -replace '^\./', '' -replace '/', '\')
        if (-not (Test-Path (Join-Path $abs "SKILL.md"))) {
            Write-Host "FAIL: plugin.json declares missing skill: $path"
            $script:errors++
        }
        if ($path -match 'concepts') {
            Write-Host "FAIL: plugin.json must not declare concepts as a skill: $path"
            $script:errors++
        }
    }

    foreach ($path in $onDisk) {
        if ($path -notin $declared) {
            $msg = "skill on disk not declared in plugin.json: $path"
            if ($path -in @('./skills/test', './skills/harden', './skills/adopt')) {
                Write-Host "FAIL: $msg"
                $script:errors++
            } else {
                Write-Host "WARN: $msg"
            }
        }
    }
} else {
    Write-Host "WARN: .claude-plugin/plugin.json missing"
}

# Shipping-phase floor: every template defaults test + harden to dedicated.
$catalogPath = Join-Path $ConceptsDir "CLASSIFICATION-CATALOG.md"
if (-not (Test-Path $catalogPath)) {
    Write-Host "FAIL: Missing classification catalog: $catalogPath"
    $script:errors++
} else {
    $catalog = Get-Content -Path $catalogPath -Raw
    $closeoutAt = $catalog.IndexOf('**Closeout**')
    if ($closeoutAt -lt 0) {
        Write-Host "FAIL: CLASSIFICATION-CATALOG.md missing Closeout defaults table"
        $script:errors++
    } else {
        $closeout = $catalog.Substring($closeoutAt)
        $templates = @(
            'fix-fast',
            'delta-fast',
            'structure-safe',
            'parity-iterative',
            'feature-standard',
            'feature-heavy'
        )
        $floorOk = $true
        foreach ($t in $templates) {
            $row = [regex]::Match($closeout, "(?m)^\s*\|\s*$t\s*\|\s*(\S+)\s*\|\s*(\S+)\s*\|")
            if (-not $row.Success) {
                Write-Host "FAIL: Closeout defaults missing template $t"
                $script:errors++
                $floorOk = $false
            } elseif ($row.Groups[1].Value -ne 'dedicated' -or $row.Groups[2].Value -ne 'dedicated') {
                Write-Host "FAIL: Closeout floor for $t must be test.mode=dedicated and harden.mode=dedicated (got $($row.Groups[1].Value) / $($row.Groups[2].Value))"
                $script:errors++
                $floorOk = $false
            }
        }
        if ($floorOk) {
            Write-Host "OK: Closeout floor (test + harden dedicated) for all templates"
        }
    }
}

# Adopt / test working-surface proof: startable frontend and backend stay in the bar.
$workingSurfaceChecks = @(
    @{ Path = (Join-Path (Join-Path $SkillsDir "adopt") "characterize.md"); Need = @('working surface', 'backend', 'frontend', 'composed') },
    @{ Path = (Join-Path (Join-Path $SkillsDir "adopt") "route.md"); Need = @('Working surfaces', 'startable backend', 'startable frontend') },
    @{ Path = (Join-Path (Join-Path $SkillsDir "implement") "testing.md"); Need = @('## Working surfaces', 'working_surfaces:') },
    @{ Path = (Join-Path $ConceptsDir "CONCEPT_STRUCTURE.md"); Need = @('working surface', 'Lock before restructure') },
    @{ Path = (Join-Path $ConceptsDir "CONCEPT_IMPLEMENTATION.md"); Need = @('working surface') },
    @{ Path = (Join-Path (Join-Path $SkillsDir "test") "SKILL.md"); Need = @('working surface') }
)
$wsOk = $true
foreach ($check in $workingSurfaceChecks) {
    if (-not (Test-Path $check.Path)) {
        Write-Host "FAIL: Missing working-surface file: $($check.Path)"
        $script:errors++
        $wsOk = $false
        continue
    }
    $text = Get-Content -Path $check.Path -Raw
    foreach ($need in $check.Need) {
        if ($text.IndexOf($need) -lt 0) {
            Write-Host "FAIL: $($check.Path) must contain '$need' (working-surface proof)"
            $script:errors++
            $wsOk = $false
        }
    }
}
if ($wsOk) {
    Write-Host "OK: Adopt/test working-surface proof (frontend + backend) in characterize, route, testing, concepts, and test"
}

function Test-FileContains {
    param([string]$Path, [string]$Needle, [string]$Label)
    if (-not (Test-Path $Path)) {
        Write-Host "FAIL: Missing $Path"
        $script:errors++
        return
    }
    $text = Get-Content -Path $Path -Raw
    if ($text.IndexOf($Needle) -lt 0) {
        Write-Host "FAIL: $Label"
        $script:errors++
    } else {
        Write-Host "OK: $Label"
    }
}

function Get-HeadingSlice {
    param(
        [string]$Text,
        [string]$StartHeading,
        [string]$EndHeading,
        [string]$Fallback,
        [ValidateSet('Fallback', 'FromStart')]
        [string]$OnMissingEnd = 'Fallback'
    )
    $start = $Text.IndexOf($StartHeading)
    if ($start -lt 0) { return $Fallback }
    if ([string]::IsNullOrEmpty($EndHeading)) {
        return $Text.Substring($start)
    }
    $end = $Text.IndexOf($EndHeading)
    if ($end -gt $start) {
        return $Text.Substring($start, $end - $start)
    }
    if ($OnMissingEnd -eq 'FromStart') {
        return $Text.Substring($start)
    }
    return $Fallback
}

function Test-SectionLists {
    param(
        [string]$Section,
        [string]$FailPrefix,
        [string]$OkPrefix,
        [string[]]$Needles
    )
    foreach ($need in $Needles) {
        if ($Section.IndexOf($need) -lt 0) {
            Write-Host "FAIL: $FailPrefix$need"
            $script:errors++
        } else {
            Write-Host "OK: $OkPrefix$need"
        }
    }
}

function Get-LockedGeneralRows {
    return @(
        @{ Prefer = 'glm-5.3'; StaleSlug = 'glm-5.2'; StaleDisplay = '| GLM-5.2 |' },
        @{ Prefer = 'gemini-helium'; StaleSlug = 'gemini-3.8-flash'; StaleDisplay = '| Gemini 3.8 Flash |' },
        @{ Prefer = 'gemini-helium'; StaleSlug = 'gemini-3.6-flash'; StaleDisplay = '| Gemini 3.6 Flash |' },
        @{ Prefer = 'qwen3.8-max'; StaleSlug = 'qwen3-coder'; StaleDisplay = '| Qwen3-Coder |' },
        @{ Prefer = 'muse-spark-1.3'; StaleSlug = 'llama-4-maverick'; StaleDisplay = '| Llama 4 Maverick |' }
    )
}

function Test-GeneralLockedRows {
    param([string]$PlatformsDir)

    $generalPlatform = Join-Path $PlatformsDir "general.md"
    $rows = Get-LockedGeneralRows
    foreach ($row in $rows) {
        $wrapped = '`' + $row.Prefer + '`'
        Test-FileContains -Path $generalPlatform -Needle $wrapped -Label "general.md prefer slug $($row.Prefer)"
    }
    if (Test-Path $generalPlatform) {
        $generalText = Get-Content -Path $generalPlatform -Raw
        foreach ($row in $rows) {
            if ($generalText.IndexOf($row.StaleDisplay) -ge 0) {
                Write-Host "FAIL: general.md still prefers stale row $($row.StaleDisplay)"
                $script:errors++
            } else {
                Write-Host "OK: general.md does not prefer stale row $($row.StaleDisplay)"
            }
        }
    }
}

function Test-ClaudeCodeCatalog {
    param([string]$ClaudePlatform)

    Test-FileContains -Path $ClaudePlatform -Needle '`claude-opus-5-6`' -Label "claude-code.md prefer claude-opus-5-6"
    Test-FileContains -Path $ClaudePlatform -Needle '`opus`' -Label "claude-code.md prefer alias opus"
    Test-FileContains -Path $ClaudePlatform -Needle '`claude-opus-5-5`' -Label "claude-code.md fallback claude-opus-5-5"
    Test-FileContains -Path $ClaudePlatform -Needle '`claude-opus-5`' -Label "claude-code.md older fallback claude-opus-5"
    Test-FileContains -Path $ClaudePlatform -Needle 'fable' -Label "claude-code.md forbids fable"
    Test-FileContains -Path $ClaudePlatform -Needle 'haiku' -Label "claude-code.md forbids haiku"
    if (Test-Path $ClaudePlatform) {
        $claudeText = Get-Content -Path $ClaudePlatform -Raw
        $claudeTables = Get-HeadingSlice -Text $claudeText -StartHeading '## High-capability' -EndHeading '' -Fallback ''
        foreach ($bannedName in @('fable', 'haiku')) {
            if ($claudeTables.IndexOf($bannedName) -ge 0) {
                Write-Host "FAIL: claude-code.md capability tables must not list $bannedName"
                $script:errors++
            } else {
                Write-Host "OK: claude-code.md capability tables omit $bannedName"
            }
        }
    }
}

function Test-CopilotCatalog {
    param([string]$CopilotPlatform)

    if (-not (Test-Path $CopilotPlatform)) { return }
    $copilotText = Get-Content -Path $CopilotPlatform -Raw
    $highPart = Get-HeadingSlice -Text $copilotText -StartHeading '## High-capability' -EndHeading '## Mid-capability' -Fallback '' -OnMissingEnd FromStart
    Test-SectionLists -Section $highPart -FailPrefix 'github-copilot.md high section must list ' -OkPrefix 'github-copilot.md high lists ' -Needles @('Grok 4.7', 'GPT-6.2 Sol', 'Gemini 4 Neon', 'Claude Opus 5.6')
    Test-NeedleCount -Section $copilotText -Needle 'gemini-4-neon' -Expected 1 -Label 'github-copilot.md names gemini-4-neon once'
    Test-NeedleCount -Section $copilotText -Needle 'gemini-4-carbon' -Expected 1 -Label 'github-copilot.md keeps gemini-4-carbon as the fallback slug'
    Test-NeedleCount -Section $copilotText -Needle 'gemini-4-argon' -Expected 0 -Label 'github-copilot.md omits gemini-4-argon'
    if ($copilotText.IndexOf('Gemini 4 Neon is the preferred capability ceiling.') -lt 0) {
        Write-Host "FAIL: github-copilot.md cost split must name Gemini 4 Neon as the preferred ceiling"
        $script:errors++
    } else {
        Write-Host "OK: github-copilot.md cost split names Gemini 4 Neon as the preferred ceiling"
    }
    if ($copilotText.IndexOf('Gemini 4 Carbon is the preferred capability ceiling.') -ge 0) {
        Write-Host "FAIL: github-copilot.md cost split still names Gemini 4 Carbon as the preferred ceiling"
        $script:errors++
    } else {
        Write-Host "OK: github-copilot.md cost split does not name Gemini 4 Carbon as the preferred ceiling"
    }
    foreach ($retired in @('Gemini 4 Argon', 'Gemini 4 Hydrogen', 'Gemini 3.8 Flash', 'Grok 4.6', 'Kimi K3', 'Claude Haiku 4.5', 'MAI Code 2', 'MAI Code 2 Flash')) {
        Test-SectionOmits -Section $copilotText -Needle $retired -FailLabel "github-copilot.md still names $retired" -OkLabel "github-copilot.md omits $retired"
    }
    $midPart = Get-HeadingSlice -Text $copilotText -StartHeading '## Mid-capability' -EndHeading '## Low-capability' -Fallback ''
    Test-SectionLists -Section $midPart -FailPrefix 'github-copilot.md mid section must list ' -OkPrefix 'github-copilot.md mid lists ' -Needles @('GPT-6.1 Terra', 'Gemini Helium', 'Claude Sonnet 5.6')
    Test-NeedleCount -Section $copilotText -Needle 'gemini-helium' -Expected 1 -Label 'github-copilot.md names gemini-helium once'
    $lowPart = Get-HeadingSlice -Text $copilotText -StartHeading '## Low-capability' -EndHeading '' -Fallback ''
    if ($lowPart.IndexOf('GPT-6 Luna') -lt 0) {
        Write-Host "FAIL: github-copilot.md low section must list GPT-6 Luna"
        $script:errors++
    } else {
        Write-Host "OK: github-copilot.md low lists GPT-6 Luna"
    }
}

function Test-CodexCatalog {
    param([string]$CodexPlatform)

    if (-not (Test-Path $CodexPlatform)) { return }
    $codexText = Get-Content -Path $CodexPlatform -Raw
    $midPart = Get-HeadingSlice -Text $codexText -StartHeading '## Mid-capability' -EndHeading '## Low-capability' -Fallback ''
    if ($midPart.IndexOf('gpt-6.1-terra') -lt 0) {
        Write-Host "FAIL: codex.md mid prefer must stay gpt-6.1-terra"
        $script:errors++
    } else {
        Write-Host "OK: codex.md mid prefer stays gpt-6.1-terra"
    }
}

function Get-InventBannedSlugs {
    return @('gpt-6-terra', 'haiku-5-5', 'claude-haiku-5')
}

function Test-InventBanContract {
    $slugs = @(Get-InventBannedSlugs)
    foreach ($dropped in @('sonnet-5-5', 'claude-sonnet-5-5', 'sonnet-5-6', 'claude-sonnet-5-6')) {
        if ($slugs -contains $dropped) {
            Write-Host "FAIL: validate-skills.ps1 invent-ban list must drop $dropped"
            $script:errors++
        } else {
            Write-Host "OK: validate-skills.ps1 invent-ban list drops $dropped"
        }
    }
    foreach ($kept in @('gpt-6-terra', 'haiku-5-5', 'claude-haiku-5')) {
        if ($slugs -notcontains $kept) {
            Write-Host "FAIL: validate-skills.ps1 invent-ban list must keep $kept"
            $script:errors++
        } else {
            Write-Host "OK: validate-skills.ps1 invent-ban list keeps $kept"
        }
    }
    $inventPhrase = 'do not ' + 'invent'
    $sonnetLabel = 'Sonnet ' + '5.6'
    $inventSuccessLines = @(Select-String -Path $PSCommandPath -Pattern $inventPhrase | Where-Object { $_.Line -match 'Write-Host' })
    if ($inventSuccessLines.Count -ne 1 -or $inventSuccessLines[0].Line.IndexOf($sonnetLabel) -ge 0) {
        Write-Host "FAIL: validate-skills.ps1 success line must not call Sonnet 5.6 invented"
        $script:errors++
    } else {
        Write-Host "OK: validate-skills.ps1 success line does not call Sonnet 5.6 invented"
    }
}

function Test-BannedPlatformSlugs {
    param([string]$PlatformsDir)

    $bannedHits = 0
    foreach ($plat in (Get-ChildItem -Path $PlatformsDir -Filter "*.md")) {
        $platText = Get-Content -Path $plat.FullName -Raw
        foreach ($banned in (Get-InventBannedSlugs)) {
            if ($platText.IndexOf($banned) -ge 0) {
                Write-Host "FAIL: $($plat.Name) invents banned slug $banned"
                $script:errors++
                $bannedHits++
            }
        }
    }
    if ($bannedHits -eq 0) {
        Write-Host "OK: platform files do not invent gpt-6-terra or Haiku 5.5"
    }
    Test-InventBanContract
}

function Test-StalePreferSlugs {
    param([string[]]$Roots)

    $stalePreferHits = 0
    foreach ($root in $Roots) {
        if (-not (Test-Path $root)) { continue }
        foreach ($conceptFile in (Get-ChildItem -Path $root -Recurse -File | Where-Object { $_.Extension -in '.md', '.ps1', '.sh' })) {
            $lineNo = 0
            foreach ($line in (Get-Content -Path $conceptFile.FullName)) {
                $lineNo++
                foreach ($row in (Get-LockedGeneralRows)) {
                    if ($line.IndexOf($row.StaleSlug) -ge 0 -and $line.IndexOf($row.Prefer) -lt 0) {
                        Write-Host "FAIL: $($conceptFile.FullName):$lineNo uses $($row.StaleSlug) outside a $($row.Prefer) fallback"
                        $script:errors++
                        $stalePreferHits++
                    }
                }
            }
        }
    }
    if ($stalePreferHits -eq 0) {
        Write-Host "OK: concept markdown keeps stale prefer slugs only beside their replacements"
    }
}

function Get-CatalogText {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        Write-Host "FAIL: Missing $Path"
        $script:errors++
        return $null
    }
    return Get-Content -Path $Path -Raw
}

function Test-NeedleCount {
    param([string]$Section, [string]$Needle, [int]$Expected, [string]$Label)

    $count = 0
    $from = 0
    while (($at = $Section.IndexOf($Needle, $from)) -ge 0) {
        $count++
        $from = $at + $Needle.Length
    }
    if ($count -ne $Expected) {
        Write-Host "FAIL: $Label (found $count, expected $Expected)"
        $script:errors++
    } else {
        Write-Host "OK: $Label"
    }
}

function Test-HighStaysOpus {
    param([string]$Section, [string]$Label)

    if ($Section.IndexOf('Claude Opus 5.6') -lt 0 -or $Section.IndexOf('Claude Sonnet') -ge 0) {
        Write-Host "FAIL: $Label high section must stay Claude Opus 5.6"
        $script:errors++
    } else {
        Write-Host "OK: $Label high section stays Claude Opus 5.6"
    }
}

function Test-SectionOmits {
    param([string]$Section, [string]$Needle, [string]$FailLabel, [string]$OkLabel)

    if ($Section.IndexOf($Needle) -ge 0) {
        Write-Host "FAIL: $FailLabel"
        $script:errors++
    } else {
        Write-Host "OK: $OkLabel"
    }
}

function Test-PickerSonnetMid {
    param(
        [string]$Text,
        [string]$Label,
        [string]$RankRow,
        [string]$RankFail,
        [string]$RankOk,
        [switch]$ForbidSlugColumn
    )

    $high = Get-HeadingSlice -Text $Text -StartHeading '## High-capability' -EndHeading '## Mid-capability' -Fallback '' -OnMissingEnd FromStart
    $mid = Get-HeadingSlice -Text $Text -StartHeading '## Mid-capability' -EndHeading '## Low-capability' -Fallback ''
    $low = Get-HeadingSlice -Text $Text -StartHeading '## Low-capability' -EndHeading '' -Fallback ''
    Test-HighStaysOpus -Section $high -Label $Label
    Test-NeedleCount -Section $mid -Needle 'Claude Sonnet 5.6' -Expected 1 -Label "$Label mid names Claude Sonnet 5.6 once"
    Test-NeedleCount -Section $low -Needle 'Claude Sonnet 5.6' -Expected 0 -Label "$Label low omits Claude Sonnet 5.6"
    Test-SectionLists -Section $mid -FailPrefix $RankFail -OkPrefix $RankOk -Needles @($RankRow)
    if ($ForbidSlugColumn) {
        Test-SectionOmits -Section $mid -Needle '| Slug |' -FailLabel "$Label mid section must not gain a slug column" -OkLabel "$Label mid section has no slug column"
    }
}

function Test-PromotedSonnet56 {
    param([string]$PlatformsDir)

    $claudePath = Join-Path $PlatformsDir "claude-code.md"
    $claudeText = Get-CatalogText -Path $claudePath
    if ($null -ne $claudeText) {
        $high = Get-HeadingSlice -Text $claudeText -StartHeading '## High-capability' -EndHeading '## Mid-capability' -Fallback '' -OnMissingEnd FromStart
        $mid = Get-HeadingSlice -Text $claudeText -StartHeading '## Mid-capability' -EndHeading '## Low-capability' -Fallback ''
        $low = Get-HeadingSlice -Text $claudeText -StartHeading '## Low-capability' -EndHeading '' -Fallback ''
        Test-HighStaysOpus -Section $high -Label 'claude-code.md'
        Test-FileContains -Path $claudePath -Needle 'Anthropic-only' -Label 'claude-code.md stays Anthropic-only'
        Test-FileContains -Path $claudePath -Needle 'Sonnet 5.6 for Routine and Moderate' -Label 'claude-code.md cost split names Sonnet 5.6 for Routine and Moderate'
        foreach ($pair in @(
                @{ Name = 'mid'; Section = $mid },
                @{ Name = 'low'; Section = $low }
            )) {
            $sectionName = $pair.Name
            $section = $pair.Section
            Test-SectionLists -Section $section -FailPrefix "claude-code.md $sectionName must list " -OkPrefix "claude-code.md $sectionName lists " -Needles @(
                'Claude Sonnet 5.6',
                '`claude-sonnet-5-6`',
                '`sonnet`',
                '`claude-sonnet-5-5`',
                '`claude-sonnet-5`'
            )
            Test-SectionOmits -Section $section -Needle 'claude-sonnet-4-6' -FailLabel "claude-code.md $sectionName still falls back to claude-sonnet-4-6" -OkLabel "claude-code.md $sectionName does not fall back to claude-sonnet-4-6"
        }
    }

    $copilotText = Get-CatalogText -Path (Join-Path $PlatformsDir "github-copilot.md")
    if ($null -ne $copilotText) {
        Test-PickerSonnetMid -Text $copilotText -Label 'github-copilot.md' -ForbidSlugColumn `
            -RankRow '| 4 | Anthropic | Claude Sonnet 5.6 | when the OpenAI and Google rows are absent |' `
            -RankFail 'github-copilot.md mid rank 4 must list ' `
            -RankOk 'github-copilot.md mid rank 4 lists '
    }

    $generalText = Get-CatalogText -Path (Join-Path $PlatformsDir "general.md")
    if ($null -ne $generalText) {
        Test-PickerSonnetMid -Text $generalText -Label 'general.md' `
            -RankRow '| 4 | Anthropic | Claude Sonnet 5.6 | `claude-sonnet-5-6`, `sonnet`, `claude-sonnet-5-5`, `claude-sonnet-5` |' `
            -RankFail 'general.md mid rank 4 must list ' `
            -RankOk 'general.md mid rank 4 lists '
    }
}

function Test-PromotedGpt62Sol {
    param([string]$PlatformsDir, [string]$ConceptsDir)

    $codexText = Get-CatalogText -Path (Join-Path $PlatformsDir "codex.md")
    if ($null -ne $codexText) {
        $high = Get-HeadingSlice -Text $codexText -StartHeading '## High-capability' -EndHeading '## Mid-capability' -Fallback '' -OnMissingEnd FromStart
        $mid = Get-HeadingSlice -Text $codexText -StartHeading '## Mid-capability' -EndHeading '## Low-capability' -Fallback ''
        $low = Get-HeadingSlice -Text $codexText -StartHeading '## Low-capability' -EndHeading '' -Fallback ''
        Test-SectionLists -Section $high -FailPrefix 'codex.md high prefer must list ' -OkPrefix 'codex.md high prefer lists ' -Needles @(
            '| 1 | OpenAI | GPT-6.2 Sol | `gpt-6.2-sol` | `gpt-6.1-sol` |'
        )
        Test-SectionOmits -Section $high -Needle '| GPT-6 Sol |' -FailLabel 'codex.md high still prefers GPT-6 Sol' -OkLabel 'codex.md high does not prefer GPT-6 Sol'
        Test-SectionLists -Section $mid -FailPrefix 'codex.md mid must list ' -OkPrefix 'codex.md mid lists ' -Needles @(
            '| 1 | OpenAI | GPT-6.1 Terra | `gpt-6.1-terra` | `gpt-6-sol` |'
        )
        Test-SectionLists -Section $low -FailPrefix 'codex.md low must list ' -OkPrefix 'codex.md low lists ' -Needles @(
            '| 1 | OpenAI | GPT-6 Luna | `gpt-6-luna` | `gpt-5.6-luna` |'
        )
        Test-FileContains -Path (Join-Path $PlatformsDir "codex.md") -Needle 'only after `gpt-6.2-sol` is insufficient' -Label 'codex.md ceiling follows gpt-6.2-sol'
        Test-FileContains -Path (Join-Path $PlatformsDir "codex.md") -Needle '`gpt-6.3-astra`' -Label 'codex.md ceiling slug is gpt-6.3-astra'
        Test-FileContains -Path (Join-Path $PlatformsDir "codex.md") -Needle '`gpt-6.2-astra` is the prior slug' -Label 'codex.md keeps gpt-6.2-astra as the prior slug'
        Test-SectionOmits -Section $codexText -Needle 'GPT-6.2 Astra' -FailLabel 'codex.md still names GPT-6.2 Astra as the ceiling' -OkLabel 'codex.md does not name GPT-6.2 Astra as the ceiling'
    }

    $copilotText = Get-CatalogText -Path (Join-Path $PlatformsDir "github-copilot.md")
    if ($null -ne $copilotText) {
        $high = Get-HeadingSlice -Text $copilotText -StartHeading '## High-capability' -EndHeading '## Mid-capability' -Fallback '' -OnMissingEnd FromStart
        $mid = Get-HeadingSlice -Text $copilotText -StartHeading '## Mid-capability' -EndHeading '## Low-capability' -Fallback ''
        Test-SectionLists -Section $high -FailPrefix 'github-copilot.md high rank 2 must list ' -OkPrefix 'github-copilot.md high rank 2 lists ' -Needles @(
            '| 2 | OpenAI | GPT-6.2 Sol | efficient OpenAI demanding pick (`gpt-6.2-sol`); fallback `gpt-6.1-sol` |'
        )
        Test-SectionLists -Section $high -FailPrefix 'github-copilot.md high rank 1 must list ' -OkPrefix 'github-copilot.md high rank 1 lists ' -Needles @(
            '| 1 | xAI | Grok 4.7 | efficient frontier pick |'
        )
        Test-SectionLists -Section $high -FailPrefix 'github-copilot.md high rank 3 must list ' -OkPrefix 'github-copilot.md high rank 3 lists ' -Needles @(
            '| 3 | Google | Gemini 4 Neon | preferred ceiling (`gemini-4-neon`); fallback `gemini-4-carbon` |'
        )
        Test-SectionLists -Section $high -FailPrefix 'github-copilot.md high rank 4 must list ' -OkPrefix 'github-copilot.md high rank 4 lists ' -Needles @(
            '| 4 | Anthropic | Claude Opus 5.6 | ceiling after Gemini 4 Neon is insufficient |'
        )
        Test-SectionLists -Section $mid -FailPrefix 'github-copilot.md mid rank 2 must list ' -OkPrefix 'github-copilot.md mid rank 2 lists ' -Needles @(
            '| 2 | Google | Gemini Helium | `gemini-helium`; when GPT-6.1 Terra is absent |'
        )
        Test-SectionLists -Section $mid -FailPrefix 'github-copilot.md mid rank 3 must list ' -OkPrefix 'github-copilot.md mid rank 3 lists ' -Needles @(
            '| 3 | OpenAI | GPT-6 Sol | when GPT-6.1 Terra and Gemini Helium are absent |'
        )
        Test-FileContains -Path (Join-Path $PlatformsDir "github-copilot.md") -Needle 'Opus 5.6 and GPT-6.3 Astra' -Label 'github-copilot.md names GPT-6.3 Astra as a ceiling'
        Test-FileContains -Path (Join-Path $PlatformsDir "github-copilot.md") -Needle 'Pass `gpt-6.3-astra` only after `gpt-6.2-sol` is insufficient' -Label 'github-copilot.md passes gpt-6.3-astra only after gpt-6.2-sol'
        Test-FileContains -Path (Join-Path $PlatformsDir "github-copilot.md") -Needle '`gpt-6.2-astra` is the prior slug' -Label 'github-copilot.md keeps gpt-6.2-astra as the prior slug'
        Test-SectionOmits -Section $copilotText -Needle 'GPT-6.2 Astra' -FailLabel 'github-copilot.md still names GPT-6.2 Astra as the ceiling' -OkLabel 'github-copilot.md does not name GPT-6.2 Astra as the ceiling'
    }

    $generalText = Get-CatalogText -Path (Join-Path $PlatformsDir "general.md")
    if ($null -ne $generalText) {
        $high = Get-HeadingSlice -Text $generalText -StartHeading '## High-capability' -EndHeading '## Mid-capability' -Fallback '' -OnMissingEnd FromStart
        $mid = Get-HeadingSlice -Text $generalText -StartHeading '## Mid-capability' -EndHeading '## Low-capability' -Fallback ''
        Test-SectionLists -Section $high -FailPrefix 'general.md high rank 2 must list ' -OkPrefix 'general.md high rank 2 lists ' -Needles @(
            '| 2 | OpenAI | GPT-6.2 Sol | `gpt-6.2-sol`, `gpt-6.1-sol` |'
        )
        Test-SectionOmits -Section $high -Needle '| GPT-6 Sol |' -FailLabel 'general.md high still prefers GPT-6 Sol' -OkLabel 'general.md high does not prefer GPT-6 Sol'
        Test-SectionLists -Section $high -FailPrefix 'general.md high rank 5 must list ' -OkPrefix 'general.md high rank 5 lists ' -Needles @(
            '| 5 | Google | Gemini 4 Neon | preferred ceiling (`gemini-4-neon`); fallback `gemini-4-carbon` |'
        )
        Test-SectionOmits -Section $high -Needle 'gemini-4-argon' -FailLabel 'general.md high still names gemini-4-argon' -OkLabel 'general.md high does not name gemini-4-argon'
        Test-SectionLists -Section $high -FailPrefix 'general.md high rank 6 must list ' -OkPrefix 'general.md high rank 6 lists ' -Needles @(
            '| 6 | Anthropic | Claude Opus 5.6 | `claude-opus-5-6`, `claude-opus-5-5`, `claude-opus-5` — ceiling; worse efficiency than Grok or GPT-6.2 Sol |'
        )
        Test-SectionLists -Section $mid -FailPrefix 'general.md mid rank 2 must list ' -OkPrefix 'general.md mid rank 2 lists ' -Needles @(
            '| 2 | Google | Gemini Helium | `gemini-helium`, `gemini-4-hydrogen` |'
        )
        Test-SectionLists -Section $mid -FailPrefix 'general.md mid rank 3 must list ' -OkPrefix 'general.md mid rank 3 lists ' -Needles @(
            '| 3 | OpenAI | GPT-6 Sol | `gpt-6-sol` |'
        )
        Test-SectionOmits -Section $generalText -Needle 'gemini-3.8-flash' -FailLabel 'general.md still names gemini-3.8-flash beside gemini-helium' -OkLabel 'general.md does not name gemini-3.8-flash'
        Test-SectionOmits -Section $generalText -Needle 'Gemini 3.8 Flash' -FailLabel 'general.md still names Gemini 3.8 Flash' -OkLabel 'general.md does not name Gemini 3.8 Flash'
        Test-FileContains -Path (Join-Path $PlatformsDir "general.md") -Needle 'Do not start on Gemini 4 Neon, GPT-6.3 Astra, or Opus' -Label 'general.md does not start on the Neon ceiling'
        Test-FileContains -Path (Join-Path $PlatformsDir "general.md") -Needle 'Astra (`gpt-6.3-astra`) only after `gpt-6.2-sol` is insufficient' -Label 'general.md passes gpt-6.3-astra only after gpt-6.2-sol'
        Test-FileContains -Path (Join-Path $PlatformsDir "general.md") -Needle '`gpt-6.2-astra` is the prior Astra slug' -Label 'general.md keeps gpt-6.2-astra as the prior slug'
    }

    $indexPath = Join-Path $ConceptsDir "PLATFORM-CATALOGS.md"
    $indexText = Get-CatalogText -Path $indexPath
    if ($null -ne $indexText) {
        Test-FileContains -Path $indexPath -Needle 'Sol** (`gpt-6.2-sol`)' -Label 'PLATFORM-CATALOGS.md efficient OpenAI pick is gpt-6.2-sol'
        Test-FileContains -Path $indexPath -Needle '**GPT-6.3 Astra**' -Label 'PLATFORM-CATALOGS.md names GPT-6.3 Astra as a ceiling'
        Test-FileContains -Path $indexPath -Needle 'Gemini 4 Neon** (`gemini-4-neon`, fallback `gemini-4-carbon`) is the preferred capability ceiling' -Label 'PLATFORM-CATALOGS.md preferred ceiling is gemini-4-neon'
        Test-FileContains -Path $indexPath -Needle 'Pass `gpt-6.3-astra` only after `gpt-6.2-sol` is insufficient' -Label 'PLATFORM-CATALOGS.md passes gpt-6.3-astra only after gpt-6.2-sol'
        Test-SectionOmits -Section $indexText -Needle 'gemini-4-argon' -FailLabel 'PLATFORM-CATALOGS.md still names gemini-4-argon' -OkLabel 'PLATFORM-CATALOGS.md does not name gemini-4-argon'
        Test-SectionOmits -Section $indexText -Needle 'GPT-6.2 Astra' -FailLabel 'PLATFORM-CATALOGS.md still names GPT-6.2 Astra as the ceiling' -OkLabel 'PLATFORM-CATALOGS.md does not name GPT-6.2 Astra as the ceiling'
        Test-SectionOmits -Section $indexText -Needle 'Sol** (`gpt-6-sol`)' -FailLabel 'PLATFORM-CATALOGS.md still names gpt-6-sol as the efficient OpenAI pick' -OkLabel 'PLATFORM-CATALOGS.md does not name gpt-6-sol as the efficient OpenAI pick'
        Test-SectionOmits -Section $indexText -Needle 'GPT-6 Astra' -FailLabel 'PLATFORM-CATALOGS.md still names GPT-6 Astra' -OkLabel 'PLATFORM-CATALOGS.md does not name GPT-6 Astra'
    }

    foreach ($untouched in @('cursor.md', 'claude-code.md')) {
        $untouchedPath = Join-Path $PlatformsDir $untouched
        $untouchedText = Get-CatalogText -Path $untouchedPath
        if ($null -ne $untouchedText) {
            Test-SectionOmits -Section $untouchedText -Needle 'gpt-6.1-sol' -FailLabel "$untouched must not gain gpt-6.1-sol" -OkLabel "$untouched does not list gpt-6.1-sol"
            Test-SectionOmits -Section $untouchedText -Needle 'gpt-6.2-sol' -FailLabel "$untouched must not gain gpt-6.2-sol" -OkLabel "$untouched does not list gpt-6.2-sol"
            Test-SectionOmits -Section $untouchedText -Needle 'gpt-6.2-astra' -FailLabel "$untouched must not gain gpt-6.2-astra" -OkLabel "$untouched does not list gpt-6.2-astra"
            Test-SectionOmits -Section $untouchedText -Needle 'gpt-6.3-astra' -FailLabel "$untouched must not gain gpt-6.3-astra" -OkLabel "$untouched does not list gpt-6.3-astra"
        }
    }

    foreach ($closed in @('cursor.md', 'claude-code.md', 'codex.md')) {
        $closedPath = Join-Path $PlatformsDir $closed
        $closedText = Get-CatalogText -Path $closedPath
        if ($null -ne $closedText) {
            Test-SectionOmits -Section $closedText -Needle 'gemini-4-argon' -FailLabel "$closed must not gain gemini-4-argon" -OkLabel "$closed does not list gemini-4-argon"
            Test-SectionOmits -Section $closedText -Needle 'gemini-helium' -FailLabel "$closed must not gain gemini-helium" -OkLabel "$closed does not list gemini-helium"
        }
    }
}

# Locked 2026-09-27 prefer slugs. Checks are written from the plan pass criteria.
$platformsDir = Join-Path $ConceptsDir "platforms"
Test-GeneralLockedRows -PlatformsDir $platformsDir
Test-ClaudeCodeCatalog -ClaudePlatform (Join-Path $platformsDir "claude-code.md")
Test-CopilotCatalog -CopilotPlatform (Join-Path $platformsDir "github-copilot.md")
Test-PromotedSonnet56 -PlatformsDir $platformsDir
Test-PromotedGpt62Sol -PlatformsDir $platformsDir -ConceptsDir $ConceptsDir
Test-CodexCatalog -CodexPlatform (Join-Path $platformsDir "codex.md")
Test-BannedPlatformSlugs -PlatformsDir $platformsDir
Test-StalePreferSlugs -Roots @($ConceptsDir, (Join-Path $RepoRoot "scripts"))

$pipelineTest = Join-Path $RepoRoot (Join-Path "scripts" "test_pipelines.py")
if (-not (Test-Path $pipelineTest)) {
    Write-Host "FAIL: Missing pipeline independence test: $pipelineTest"
    $script:errors++
} else {
    $python = $null
    foreach ($candidate in @("python3", "python")) {
        if (Get-Command $candidate -ErrorAction SilentlyContinue) {
            $python = $candidate
            break
        }
    }
    if (-not $python) {
        Write-Host "FAIL: python3 is required to run scripts/test_pipelines.py"
        $script:errors++
    } else {
        & $python $pipelineTest
        if ($LASTEXITCODE -ne 0) {
            Write-Host "FAIL: pipeline independence checks failed"
            $script:errors++
        } else {
            Write-Host "OK: pipeline independence checks"
        }
        $copilotCatalogTest = Join-Path $RepoRoot (Join-Path "scripts" "test_copilot_catalog.py")
        & $python $copilotCatalogTest
        if ($LASTEXITCODE -ne 0) {
            Write-Host "FAIL: Copilot catalogue lock failed"
            $script:errors++
        } else {
            Write-Host "OK: Copilot catalogue lock"
        }
    }
}

if ($errors -gt 0) {
    Write-Host ""
    Write-Host "Validation failed with $errors error(s)."
    exit 1
}

Write-Host ""
Write-Host "All skills and concepts validated."
