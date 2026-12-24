# config.nu
#
# Installed by:
# version = "0.113.1"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# Nushell sets "sensible defaults" for most configuration settings, 
# so your `config.nu` only needs to override these defaults if desired.
#
# You can open this file in your default editor using:
#     config nu
#
# You can also pretty-print and page through the documentation for configuration
# options using:
#     config nu --doc | nu-highlight | less -R
$env.config.show_banner = false

$env.config.hooks.display_output = {|| table --icons }
$env.config.hooks.env_change = {
    PWD: [{|before, after| ls | table --icons | print }]
}

$env.config.buffer_editor = "nvim"
$env.config.table.mode = "light"
$env.config.table.trim = {
    methodology: "truncating"
    wrapping_try_keep_words: true
}
$env.config.footer_mode = "never"

$env.config.history = {
    file_format: sqlite
    max_size: 100_000
    sync_on_enter: true
    isolation: false
}

$env.config.edit_mode = "vi"
$env.config.cursor_shape = {
    vi_insert: line
    vi_normal: block
}

$env.config.completions = {
    case_sensitive: false
    quick: true
    partial: true
    algorithm: "fuzzy"
    persistent_menus: true
}

# 各親ディレクトリに cwd までの段数を添える (cd -N の N): ~:3\ghq:2\github.com:1\Namacha411
def number-parents []: string -> string {
    let parts = ($in | path split)
    let last = ($parts | length) - 1
    if $last < 1 {
        return ($parts | path join)
    }
    $parts
    | enumerate
    | each {|part|
        if $part.index == $last {
            $part.item
        } else {
            $"($part.item | str trim --right --char (char path_sep))(ansi yellow):($last - $part.index)(ansi cyan_bold)"
        }
    }
    | str join (char path_sep)
}

$env.PROMPT_COMMAND_RIGHT = ""
$env.PROMPT_COMMAND = {||
    let shell_name = "nu"

    let dir = match (do --ignore-errors { $env.PWD | path relative-to $nu.home-dir }) {
        null => $env.PWD
        "" => "~"
        $relative_pwd => ([~ $relative_pwd] | path join)
    }

    let git_result = (git branch --show-current | complete)
    let git_part = if ($git_result.exit_code == 0 and ($git_result.stdout | str trim) != "") {
        $" (ansi yellow)\(($git_result.stdout | str trim)\)(ansi reset)"
    } else {
        ""
    }

    let shell_part = $"(ansi purple_bold)[($shell_name)](ansi reset)"
    let dir_part = $"(ansi cyan_bold)($dir | number-parents)(ansi reset)"
    let time_part = $"(ansi white_dimmed)(date now | format date '%H:%M:%S')(ansi reset)"

    $"($shell_part) ($dir_part)($git_part)\n($time_part) "
}
$env.PROMPT_INDICATOR = $"(ansi green_bold)>(ansi reset) "
$env.PROMPT_INDICATOR_VI_INSERT = $"(ansi green_bold)>(ansi reset) "
$env.PROMPT_INDICATOR_VI_NORMAL = $"(ansi green_bold):(ansi reset) "

def ":q" [] {
    exit
}

def --env scratch [
    name?: string # file to create and open in nvim, e.g. main.py
] {
    let dir = (mktemp -d)
    cd $dir
    if $name != null {
        touch $name
        nvim $name
    }
    print $"scratch: ($dir)"
}

def --env ghq-pick [] {
    let root = (ghq root | str trim)
    let repo = (ghq list | lines | input list --fuzzy "repository")
    if ($repo | is-empty) {
        return
    }
    cd ($root | path join $repo)
}

def gb-pick [] {
    let branch = (
        git for-each-ref --format "%(refname)" refs/heads refs/remotes
        | lines
        | where not ($it ends-with "/HEAD")
        | each {|ref|
            {
                label: ($ref | str replace -r '^refs/(heads|remotes)/' '')
                branch: ($ref | str replace -r '^refs/(heads/|remotes/[^/]+/)' '')
            }
        }
        | input list --fuzzy --display label "branch"
    )
    if ($branch | is-not-empty) {
        git checkout $branch.branch
    }
}

# yazi を終了したときのディレクトリへ移動する (https://yazi-rs.github.io/docs/quick-start)
def --env y [...args] {
    let tmp = (mktemp -t "yazi-cwd.XXXXXX")
    ^yazi ...$args --cwd-file $tmp
    let cwd = (open $tmp)
    if $cwd != $env.PWD and ($cwd | path exists) {
        cd $cwd
    }
    rm -fp $tmp
}

source ~/.zoxide.nu

# cd -N で N 階層上へ、それ以外は zoxide に任せる (移動後の一覧は PWD フックが表示する)
def --env --wrapped __cd [...rest: directory] {
    let up = ($rest | str join " " | parse --regex '^-(?<n>\d+)$')
    if ($up | is-empty) {
        __zoxide_z ...$rest
    } else {
        cd ("." | append (0..<($up.0.n | into int) | each { ".." }) | path join)
    }
}
# def cd にすると定義が巻き上げられ、.zoxide.nu 内の cd まで置き換わって無限再帰しうるので alias にする
alias cd = __cd
