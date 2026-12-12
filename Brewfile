# frozen_string_literal: true

def work_machine?
  File.exist?(File.join(Dir.home, '.work_machine'))
end

tap 'd12frosted/emacs-plus', trusted: true
tap 'mvndaemon/mvnd', trusted: true

# Easy file encryption
brew 'age'
# Used by Emacs (flyspell)
brew 'aspell'
# Wrangle AWS
brew 'awscli' if work_machine?
# A better find
brew 'bfs'
# Apple-optimized container support
brew 'container' unless MacOS.version < :tahoe || work_machine?
# GNU version of ls
brew 'coreutils'
# Print information about the system
brew 'fastfetch'
# Used by yt-dlp to wrangle videos
brew 'ffmpeg'
# Classic game
brew 'fheroes2' unless work_machine?
# Main shell
brew 'fish'
# Fuzzy-find anything
brew 'fzf'
# GitHub CLI
brew 'gh'
# Used by Emacs (magit) for automatic rebasing
brew 'git-absorb'
# Render Markdown in the terminal
brew 'glow'
# Probably the best language
brew 'go'
# Language server for the best language
brew 'gopls'
# A better ping, with a graph
brew 'gping'
# Package manager for Kubernetes
brew 'helm' if work_machine?
# Test network throughput
brew 'iperf3'
# Language server for a decent language
brew 'jdtls'
# Wrangle JSON
brew 'jq'
# Interactive Kubernetes CLI
brew 'k9s' if work_machine?
# Run a local Kubernetes cluster
brew 'kind' if work_machine?
# Standard Kubernetes CLI
brew 'kubectl' if work_machine?
# Run LLMs locally
brew 'llama.cpp'
# CLI for Mac App Store
brew 'mas'
# A better ssh
brew 'mosh'
# A better ping, without the graph
brew 'mtr'
# A better Maven frontend
brew 'mvndaemon/mvnd/mvnd'
# Runtime for a horrible language
brew 'node@24' if work_machine?
# A decent language
brew 'openjdk@25' if work_machine?
# Convert between many text formats
brew 'pandoc'
# A slightly better npm
brew 'pnpm' if work_machine?
# Wrangle containers
brew 'podman'
# Encode text as a QR code
brew 'qrencode'
# rsync for cloud storage
brew 'rclone'
# Backup
brew 'restic'
# A better grep
brew 'ripgrep'
# The only reasonable way to transfer files
brew 'rsync'
# Another horrible language
brew 'ruby' if work_machine?
# Unpack most archive formats
brew 'sevenzip'
# Bash linter
brew 'shellcheck'
# Bash formatter
brew 'shfmt'
# IP calculator
brew 'sipcalc'
# Test link speed
brew 'speedtest-go'
# Go linter using static analysis
brew 'staticcheck'
# Wrangle locally compiled programs
brew 'stow'
# Record the terminal
brew 't-rec' if work_machine?
# Count lines of code
brew 'tokei'
# Trash files from the command line. Sonoma comes with trash command
brew 'trash' if MacOS.version < :sonoma
# Pretty-print a directory tree
brew 'tree'
# Modern Python package manager
brew 'uv'
# Execute a program periodically
brew 'watch'
# Wrangle VPN configuration
brew 'wireguard-tools'
# A decent password manager
cask '1password' if work_machine?
# A better Spotlight and clipboard history
cask 'alfred' if MacOS.version < :sonoma
# Overly confident junior developer / assistant
cask 'claude' if work_machine?
# Make C++ bearable
cask 'clion' if work_machine?
# The true editor
cask 'd12frosted/emacs-plus/emacs-plus-app'
# The last truly open browser
cask 'firefox'
# Customized version of an excellent programming font
cask 'font-aporetic'
# An open font inspired by Berkeley Mono
cask 'font-ioskeley-mono'
# A good terminal emulator
cask 'ghostty'
# Video player
cask 'iina'
# Java IDE
cask 'intellij-idea' if work_machine?
# Password manager
cask 'keepassxc' unless work_machine?
# Clipboard history. Sonoma is required since 2.x
cask 'maccy' if MacOS.version >= :sonoma
# Adjust brightness of external monitors
cask 'monitorcontrol'
# RSS client
cask 'netnewswire' unless work_machine?
# Window manager
cask 'rectangle'
# A great game distribution service
cask 'steam' unless work_machine?
# A streaming service that is more convenient than piracy
cask 'spotify'
# Synchronize files without the cloud
cask 'syncthing-app' unless work_machine?
# WireGuard with magic sauce
cask 'tailscale-app' if work_machine?
# Create music
mas 'GarageBand', id: 682_658_836 unless work_machine?
# Slides
mas 'Keynote', id: 361_285_480 unless work_machine?
# Spreedsheets
mas 'Numbers', id: 361_304_891 unless work_machine?
# Documents
mas 'Pages', id: 361_309_726 unless work_machine?
# WireGuard client
mas 'WireGuard', id: 1_451_685_025 unless work_machine?
# Edit movies
mas 'iMovie', id: 408_981_434 unless work_machine?
