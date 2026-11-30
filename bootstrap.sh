#!/bin/zsh

# vim:fdm=marker

# Options                                                                   {{{1
# ==============================================================================

setopt EXTENDED_GLOB

# Constants                                                                 {{{1
# ==============================================================================

computerName=$(scutil --get ComputerName)

# Files to link to in $HOME
FILES=(
    "ctags/.ctags"
    "ssh/.ssh"
    "chemacs/.emacs-profiles.el"
    "claude-code/.claude"
    "codex/.codex"
    "doom/.doom.d"
    "git/.gitconfig"
    "git/.githooks"
    "github-copilot/.copilot"
    "leiningen/.lein"
    "motd/.hushlogin"
    "nethack/.nethackrc"
    "pylint/.pylintrc"
    "q/.qrc"
    "ripgrep/.ripgreprc"
    "tmux/.tmux.conf"
    "vale/.vale.ini"
    "zsh/.bash_env"
    "zsh/.bash_profile"
    "zsh/.bashrc"
    "zsh/.shell_env.${computerName}"
    "zsh/.shell_env"
    "zsh/.shell_env.no-commit"
    "zsh/.zsh-completion"
    "zsh/.zshenv"
    "zsh/.zshrc"
    "zsh/.zshrc.${computerName}"
    "zsh/.zshrc.darwin"
)

# Files to link to in $HOME/.config
CONFIG_DIRS=(
    "htop/htop"
    "tmuxinator/tmuxinator"
    "yamllint/yamllint"
    "ncspot/ncspot"
    "lazygit/lazygit"
    "ranger/ranger"
)

RED='\033[0;31m'
GREEN='\033[0;32m'
NO_COLOR='\033[0m'
CLEAR_LINE='\r\033[K'

# Functions                                                                 {{{1
# ==============================================================================

# Display success message
# msg_success "Something succeeded"
function msg_success() {
    declare msg=$1
    printf "${CLEAR_LINE}${GREEN}✔ ${msg}${NO_COLOR}\n"
}

# Display a warning message
# msg_error "An error occurred"
function msg_error() {
    declare msg=$1
    printf "${CLEAR_LINE}${RED}✘ ${msg}${NO_COLOR}\n"
}

function relative-path() {
    [[ $1 = /* ]] && echo "$1" || echo "$PWD/${1#./}"
}

function create-link() {
    local targetDir=$1
    local file=$2
    local linkName=${3:-}

    local localPath=$(relative-path "$file")
    local targetName=${linkName:-$(basename "$localPath")}
    local homePath="$targetDir/$targetName"

    if ! mkdir -p "$targetDir"; then
        msg_error "Error:   could not create directory $targetDir"
        return 1
    fi

    if [[ -L "$homePath" ]]; then
        local linkTarget=$(readlink -- "$homePath")
        if [[ "$linkTarget" = "$localPath" ]]; then
            msg_success "Exists:  $homePath -> $localPath"
        else
            msg_error "Error:   $homePath -> $linkTarget exists (should point to $localPath)"
        fi
    elif [[ -e "$homePath" ]]; then
        msg_error "Error:   $homePath cannot be created because a file exists at that path"
    else 
        if ln -s "$localPath" "$homePath"; then
            msg_success "Created: $homePath -> $localPath"
        else
            msg_error "Error:   failed to create $homePath -> $localPath"
            return 1
        fi
    fi
}

function create-links-for-files() {
    local targetDir=$1 
    shift
    local files=("$@")

    for file in "${files[@]}"
    do
        if [[ -e $file ]]; then
            create-link "$targetDir" "$file"
        else
            msg_error "Error:   $file not found"
        fi
    done
}

function create-links-for-files-at-path() {
    local targetDir=$1 
    local sourceDir=$2 

    while IFS= read -r -d '' file
    do
        if [[ -e $file ]]; then
            create-link "$targetDir" "$file"
        else
            msg_error "Error:   $file not found"
        fi
    done < <(find "$sourceDir" -type f -print0)
}

# Installation                                                              {{{1
# ==============================================================================

# General                           {{{2
# ======================================

create-links-for-files "$HOME"         "${FILES[@]}"

mkdir -p "$HOME/.config/"
create-links-for-files "$HOME/.config" "${CONFIG_DIRS[@]}"

# K9s                               {{{2
# ======================================

create-links-for-files-at-path "$HOME/Library/Application Support/k9s" k9s

# Emacs                             {{{2
# ======================================

if [ -d ~/.emacs.d ]; then
    pushd ~/.emacs.d > /dev/null || exit 1
    remoteUrl=$(git remote get-url origin)
    if [ "${remoteUrl}" = "https://github.com/plexus/chemacs2.git" ]; then
        msg_success "Exists:  ~/.emacs.d -> ${remoteUrl}"
    else
        msg_error "Exists:  ~/.emacs.d exists and does not point to ${remoteUrl}"
    fi
    popd > /dev/null || exit 1
else
    git clone https://github.com/plexus/chemacs2.git ~/.emacs.d
fi

# SSH                               {{{2
# ======================================

# Default to personal config until reconfigured
create-link "$HOME/.ssh" "ssh/.ssh/ssh-configs/personal-ssh-config" config

# AI instructions                   {{{2
# ======================================

if output=$(ai-instructions/check 2>&1); then
    msg_success "Exists:  AI instruction files -> ai-instructions/AGENTS.md"
else
    msg_error "Error:   AI instruction files out of sync"
    printf '%s\n' "$output"
fi
