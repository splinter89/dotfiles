# config.nu
#
# Installed by:
# version = "0.116.1"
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
$env.config.buffer_editor = "notepad4"
$env.config.show_banner = false

oh-my-posh init nu --config ($nu.default-config-dir | path join "night-owl.omp.json")

alias cat = open --raw
alias cz = chezmoi
alias cza = cz apply
alias czd = cz diff --exclude=scripts
alias czd-no-pager = czd --no-pager
alias cze = cz edit
alias czi = cz init
alias la = ls -la
alias ll = ls -l
alias yt = yt-dlp --user-agent "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/156.0.0.0 Safari/537.36"
alias yt-1440 = yt -f "bv*[height<=1440]+ba"
alias yt-subs = yt --skip-download --write-sub --sub-format "srt" --sub-langs "all,-live_chat"

# SHA-256 of one file, or a table of hashes for several
def sha256 [...files: path] {
    let hashes = $files | each {|f| {file: $f, sha256: (open --raw $f | hash sha256)} }
    if ($hashes | length) == 1 { $hashes.0.sha256 } else { $hashes }
}
