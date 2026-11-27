# Clean up package-manager caches and stale temp files to free disk space.
#
# Usage:
#   nu scripts/clean-caches.nu              # run all cleanups
#   nu scripts/clean-caches.nu --dry-run    # show what would run
#   nu scripts/clean-caches.nu --temp-days 14

# Cache-cleaning commands. Each is skipped when its tool is not installed.
const TASKS = [
    [name    cmd];
    [uv      [uv cache clean]]
    [bun     [bun pm cache rm]]
    [npm     [npm cache clean --force]]
    [go      [go clean -cache]]
    [scoop   [scoop cleanup --all --cache]]
    [scoop   [scoop cache rm '*']]
]

def free-bytes []: nothing -> filesize {
    let home_drive = ($nu.home-dir | path parse | get prefix)
    sys disks
    | where {|d| $d.mount | str starts-with $home_drive }
    | get 0.free
}

def run-task [task: record, dry_run: bool]: nothing -> record {
    if (which $task.name | is-empty) {
        return {task: ($task.cmd | str join ' '), status: "skipped (not installed)"}
    }
    let line = ($task.cmd | str join ' ')
    if $dry_run {
        return {task: $line, status: "dry-run"}
    }
    print $"(ansi cyan)>> ($line)(ansi reset)"
    let result = (run-external ...$task.cmd | complete)
    let status = if $result.exit_code == 0 { "ok" } else {
        $"failed \(exit ($result.exit_code)\): ($result.stderr | str trim | lines | last 1 | str join)"
    }
    {task: $line, status: $status}
}

# Remove top-level entries in %TEMP% not modified within `days`.
def clean-temp [days: int, dry_run: bool]: nothing -> record {
    let cutoff = ((date now) - ($days * 1day))
    let targets = (ls --all $env.TEMP | where modified < $cutoff)
    let label = $"remove ($targets | length) entries in %TEMP% older than ($days) days"
    if $dry_run {
        return {task: $label, status: "dry-run"}
    }
    print $"(ansi cyan)>> ($label)(ansi reset)"
    # Files held open by running programs cannot be deleted; skip them.
    let failed = ($targets | each {|t|
        try { rm --recursive --permanent $t.name; null } catch { $t.name }
    } | compact | length)
    let status = if $failed == 0 { "ok" } else { $"ok \(($failed) in use, skipped\)" }
    {task: $label, status: $status}
}

def main [
    --dry-run          # only list the cleanups that would run
    --temp-days: int = 7 # age threshold for %TEMP% entries
] {
    let before = (free-bytes)
    let results = (
        $TASKS | each {|t| run-task $t $dry_run }
        | append (clean-temp $temp_days $dry_run)
    )
    print ($results | table --index false)
    if not $dry_run {
        let after = (free-bytes)
        print $"free space: ($before) -> ($after) \(+($after - $before)\)"
    }
}
