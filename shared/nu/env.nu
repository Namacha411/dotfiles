# env.nu
#
# Installed by:
# version = "0.113.1"
#
# Previously, environment variables were typically configured in `env.nu`.
# In general, most configuration can and should be performed in `config.nu`
# or one of the autoload directories.
#
# This file is generated for backwards compatibility for now.
# It is loaded before config.nu and login.nu
#
# See https://www.nushell.sh/book/configuration.html
#
# Also see `help config env` for more options.
#
# You can remove these comments if you want or leave
# them for future reference.
$env.PATH = ($env.PATH | prepend ($nu.home-dir | path join ".local" "bin"))
$env.PATH = ($env.PATH | prepend ($nu.home-dir | path join ".bun" "bin"))
$env.COLORTERM = "truecolor"

zoxide init nushell | save -f ~/.zoxide.nu

# yazi: Scoop 版 file は -L 非対応で MIME 判定に失敗するため Scoop 版 git 同梱の file を使う
if $nu.os-info.name == "windows" {
    $env.YAZI_FILE_ONE = ($env.USERPROFILE | path join 'scoop\apps\git\current\usr\bin\file.exe')
}
