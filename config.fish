# -*- mode: fish -*-

########## Environment ##########

set -l uname (uname)

# Locale
switch $uname
    case Darwin
        set -gx LANG en_US.UTF-8
        # Norwegian time locale
        set -gx LC_TIME no_NO.UTF-8
    case Linux
        set -gx LANG en_US.UTF-8
        # Norwegian locale on Linux is named differently
        set -gx LC_TIME nb_NO.UTF-8
end

# Set TERM
switch $TERM
    case "xterm*"
        set -gx TERM xterm-256color
    case "screen*" "tmux*"
        # OS may lack terminfo entry for tmux-256color
        # https://github.com/tmux/tmux/issues/2262
        set -gx TERM screen-256color
end

# Homebrew
if [ -x /opt/workbrew/bin/brew ]
    eval $(/opt/workbrew/bin/brew shellenv fish)
else if [ -x /usr/local/bin/brew ]
    eval $(/usr/local/bin/brew shellenv fish)
else if [ -x /opt/homebrew/bin/brew ]
    eval $(/opt/homebrew/bin/brew shellenv fish)
end
if command -q brew
    set -gx HOMEBREW_NO_ANALYTICS 1
    set -gx HOMEBREW_NO_AUTO_UPDATE 1
    set -gx HOMEBREW_NO_ENV_HINTS 1
end

# Set PATH
#
# System-wide executables not owned by the OS
fish_add_path --global /usr/local/bin
# Keg-only formulae
fish_add_path --global "$HOMEBREW_PREFIX/opt/node@24/bin"
fish_add_path --global "$HOMEBREW_PREFIX/opt/pnpm@10/bin"
fish_add_path --global "$HOMEBREW_PREFIX/opt/ruby/bin"
fish_add_path --global "$HOMEBREW_PREFIX/opt/trash/bin"
# JetBrains wrappers (for example 'idea') for opening files from CLI
fish_add_path --global "$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
# Language-specific executables
fish_add_path --global "$HOME/.gem/ruby/4.0.0/bin"
fish_add_path --global "$HOME/.cargo/bin"
fish_add_path --global "$HOME/go/bin"
# User-specific executables
fish_add_path --global "$HOME/.local/bin"

# Set CDPATH
set -gx CDPATH . $HOME $HOME/git

# Configure less
if command -q less
    # -R          : render ANSI escape sequences
    # -i          : ignore case when searching
    # -c          : repaint screen from the top
    # --use-color : use colors in the UI
    set -gx LESS "-Ric --use-color"
    set -gx PAGER less
end

# Set EDITOR, from most to least preferred
if command -q emacsclient
    set -gx EDITOR emacsclient
else if command -q emacs
    set -gx EDITOR emacs
else if command -q mg
    set -gx EDITOR mg
else if command -q vim
    set -gx EDITOR vim
else if command -q vi
    set -gx EDITOR vi
end

# Use bfs as find command in fzf
if command -q fzf
    and command -q bfs
    set -gx FZF_DEFAULT_COMMAND bfs
    set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
end

# Do not use a pager for GitHub CLI
if command -q gh
    set -gx GH_PAGER cat
end

# Kill mosh-server if it has been inactive for a week
if command -q mosh-server
    set -gx MOSH_SERVER_NETWORK_TMOUT 604800
end

# GOPATH
[ -d "$HOME/go" ] && set -gx GOPATH $HOME/go

# JAVA_HOME
if [ -x /usr/libexec/java_home ]
    set -l jdk_root /opt/homebrew/opt/openjdk@25/libexec/openjdk.jdk
    set -l jdk_link ~/Library/Java/JavaVirtualMachines/openjdk-25.jdk
    if test -d $jdk_root && not test -L $jdk_link
        ln -s $jdk_root $jdk_link
    end
    set -l java_home (/usr/libexec/java_home 2> /dev/null)
    if [ -n "$java_home" ]
        set -gx JAVA_HOME $java_home
    end
end

# Disable telemetry for GitHub CLI
if command -q gh
    set -gx GH_TELEMETRY false
end

# Config below is only relevant for interactive use
if not status is-interactive
    return 0
end

########## Keybindings ##########

# C-x C-e edits command
bind ctrl-x,ctrl-e edit_command_buffer

########## Aliases ##########

# Show restic diff for the most recent snapshot. If offset is given, show the
# diff for the nth most recent snapshot instead
function restic-review
    set offset $argv[1]
    if [ -z "$offset" ]
        set offset 0
    end
    set matched (string match --regex "^[0-9]+" $offset)
    if [ (count $argv) -gt 1 ]
        or [ "$matched" != "$offset" ]
        echo "usage: restic-review [OFFSET]" 1>&2
        return 1
    end
    restic snapshots --group-by host --host (hostname -s) |
        grep -Eo "^[a-f0-9]{8,}" | tail -(math 2 + $offset) |
        head -2 |
        xargs -r restic diff
end

# ls alias
set -l ls ls
set -l ls_opts "--color=auto"
set -l ls_opts_gnu "$ls_opts --group-directories-first"
switch $uname
    case Darwin
        if command -q gls
            set ls gls
            set ls_opts "$ls_opts_gnu"
        end
    case FreeBSD
        if command -q gnuls
            set ls gnuls
            set ls_opts "$ls_opts_gnu"
        end
    case Linux
        set ls_opts "$ls_opts_gnu"
end
alias ls "$ls $ls_opts"
alias ll "$ls $ls_opts -Alh"

# A shell variant of the locate-dominating-file function found in Emacs
function locate-dominating-file
    if [ (count $argv) -lt 2 ]
        echo "usage: locate-dominating-file START-PATH FILE" 1>&2
        return 1
    end
    set file $argv[1]
    set name $argv[2]
    set dir $file
    # If given file is indeed a file, we start in its directory
    if not [ -d "$dir" ]
        set dir (path dirname "$dir")
    end
    if not [ -d "$dir" ]
        echo "locate-dominating-file: $dir is not a directory" 1>&2
        return 1
    end
    set cur_dir $dir
    while true
        set cur_dir (realpath $cur_dir)
        if [ -e "$cur_dir/$name" ]
            echo "$cur_dir"
            break
        else if [ "$cur_dir" = / ]
            echo "locate-dominating-file: $name not found in $dir or any of its parents" 1>&2
            return 1
        end
        set cur_dir "$cur_dir/.."
    end
end

# Change directory to the nearest one containing the given file or directory
#
# Example:
#
# ~/project/some/deep/path$ cdn .git # or README.md, go.mod etc.
# ~/project$
#
function cdn
    set path (locate-dominating-file "$PWD" $argv[1])
    [ -n "$path" ] && cd "$path"
end

# Change directory to a working tree inside ~/git
function cdt
    set git_root ~/git
    if [ ! -d "$git_root" ]
        echo "cdt: $git_root is not a directory" 1>&2
        return 1
    end
    set dirs "$git_root"/*/.claude/worktrees/*/ (path dirname "$git_root"/*/.git)
    set worktree (
    for d in $dirs
        printf '%s\t%s\n' (path basename $d) $d
    end | sort \
        | column -t \
        | fzf --reverse --height=40% --exit-0 --accept-nth=2
    )
    if [ -d "$worktree" ]
        cd "$worktree"
    else
        echo "cdt: no working tree selected" 1>&2
        return 1
    end
end

# Open directory as a magit-status buffer in Emacs
function magit
    set repo $argv[1]
    if [ -z "$repo" ]
        set repo "."
    end
    set git_root (git -C "$repo" rev-parse --show-toplevel 2> /dev/null)
    if [ $status -ne 0 ]
        echo "magit: not a git repository: $repo" 1>&2
        return 1
    end
    emacsclient -e "(progn (magit-status \"$git_root\") (delete-other-windows))" >/dev/null
    if command -q osascript
        osascript -e "tell application \"Emacs\" to activate"
    end
end

# Create a new session for the given directory in Claude for Mac
function cld
    set dir $argv[1]
    if [ -z "$dir" ]
        set dir $PWD
    end
    set url_dir (string escape --style=url -- $dir)
    open "claude://code/new?folder=$url_dir"
end

# Abbreviations (expand when typed)
abbr --add diff "diff -u"
abbr --add ec "emacsclient -n"
abbr --add mg "mg -n"
abbr --add ta 'tmux new-session -AD -s $LOGNAME'
abbr --add week "date +%V"
abbr --add reload "exec fish"
# Avoid sending LC_TIME. See comment at the start of this file
abbr --add mosh "env -u LC_TIME mosh"
if command -q bfs
    # Prefer bfs as find. This is an alias because bfs is compatible with find
    # flags, so the alias doesn't hide anything
    alias find bfs
end
if command -q brew
    abbr --add pkgup "brew update && brew upgrade"
    abbr --add pkgls "sort (brew leaves | psub) (brew list --cask | psub)"
else if command -q apt
    abbr --add pkgup "sudo apt update && sudo apt upgrade"
    # This is the most precise method I've found for answering the question
    # "which packages did I install explicitly?"
    #
    # https://bugs.debian.org/cgi-bin/bugreport.cgi?bug=727799
    # https://stackoverflow.com/q/58309013/22831
    abbr --add pkgls 'sudo grep -oP "Unpacking \K[^: ]+" /var/log/installer/syslog | sort -u | comm -13 /dev/stdin (apt-mark showmanual | sort | psub)'
else if command -q rpm-ostree
    abbr --add pkgup "rpm-ostree upgrade --preview"
    abbr --add pkgls "rpm-ostree status --json | jq -r '.deployments|map(select(.booted))|.[].packages[]' "
end

########## Extensions ##########

set -l fzf_ext_brew $HOMEBREW_PREFIX/opt/fzf/shell/key-bindings.fish
set -l fzf_ext_debian /usr/share/doc/fzf/examples/key-bindings.fish
set -l fzf_ext_fedora /usr/share/fzf/shell/key-bindings.fish

if source $fzf_ext_brew 2>/dev/null || source $fzf_ext_debian 2>/dev/null || source $fzf_ext_fedora 2>/dev/null
    fzf_key_bindings
end

########## Appearance ##########

# Remove greeting
set fish_greeting

# Prompt
set -g __fish_git_prompt_color_branch red
set -g fish_color_user green
set -g fish_color_host green
set -g fish_color_at green
set -g fish_color_cwd blue
set -g fish_color_command green
# Make autosuggestion text slightly brighter
set -g fish_color_autosuggestion 8a8a8a
# Use same color for comments
set -g fish_color_comment $fish_color_autosuggestion

# Local configuration
source $HOME/.config/fish/local.fish 2>/dev/null
