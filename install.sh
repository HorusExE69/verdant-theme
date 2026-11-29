#!/usr/bin/env bash
# ==========================================
#  🌿 Verdant installer
#  Installs the Verdant theme + the JustTab plugin into Oh My Zsh
#  and enables both in ~/.zshrc.
# ==========================================
#
# Usage: ./install.sh [options]
#   --no-justtab   install the theme only
#   --no-zshrc     don't touch ~/.zshrc (print what to add instead)
#   --font         also install JetBrainsMono Nerd Font (no sudo, Linux)
#   -y, --yes      answer yes to every question
#   -h, --help     show this help

set -euo pipefail

THEME_VERSION="3.1"
JUSTTAB_REPO="https://github.com/HorusExE69/JustTab.git"
OMZ_INSTALL="https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SRC="$SCRIPT_DIR/verdant${THEME_VERSION}.zsh-theme"
JUSTTAB_SRC="$SCRIPT_DIR/plugins/justtab"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"

WITH_JUSTTAB=1
EDIT_ZSHRC=1
WITH_FONT=0
ASSUME_YES=0

# ---------- colors ----------
if [[ -t 1 ]]; then
	PINK=$'\e[38;2;242;167;195m'; MINT=$'\e[38;2;168;220;197m'
	LAV=$'\e[38;2;185;167;232m';  GREY=$'\e[38;2;155;145;165m'
	BOLD=$'\e[1m'; RESET=$'\e[0m'
else
	PINK= MINT= LAV= GREY= BOLD= RESET=
fi

step() { printf '%s🌿 %s%s\n' "$MINT$BOLD" "$1" "$RESET"; }
ok()   { printf '   %s✔%s %s\n' "$MINT" "$RESET" "$1"; }
info() { printf '   %s%s%s\n' "$GREY" "$1" "$RESET"; }
warn() { printf '   %s!%s %s\n' "$PINK" "$RESET" "$1"; }
die()  { printf '%s✘ %s%s\n' "$PINK$BOLD" "$1" "$RESET" >&2; exit 1; }

ask() {
	# ask "question" → 0 for yes
	(( ASSUME_YES )) && return 0
	[[ -t 0 ]] || return 1
	local reply
	read -r -p "   ${LAV}?${RESET} $1 [y/N] " reply
	[[ $reply == [yYoO]* ]]
}

usage() { sed -n '8,14p' "$0" | sed 's/^# \{0,1\}//'; }

for arg in "$@"; do
	case $arg in
		--no-justtab) WITH_JUSTTAB=0 ;;
		--no-zshrc)   EDIT_ZSHRC=0 ;;
		--font)       WITH_FONT=1 ;;
		-y|--yes)     ASSUME_YES=1 ;;
		-h|--help)    usage; exit 0 ;;
		*)            usage; die "Unknown option: $arg" ;;
	esac
done

printf '\n%s  🌿 Verdant %s installer%s\n\n' "$PINK$BOLD" "$THEME_VERSION" "$RESET"

# ---------- 1. requirements ----------
step "Checking requirements"

[[ -f $THEME_SRC ]] || die "verdant${THEME_VERSION}.zsh-theme not found next to install.sh"

if command -v zsh >/dev/null 2>&1; then
	ok "zsh $(zsh --version | awk '{print $2}')"
else
	die "zsh is not installed (Ubuntu: sudo apt install zsh, macOS: it's already there)"
fi

OMZ_DIR="${ZSH:-$HOME/.oh-my-zsh}"
if [[ ! -d $OMZ_DIR ]]; then
	warn "Oh My Zsh is not installed"
	if ask "Install Oh My Zsh now?"; then
		command -v curl >/dev/null 2>&1 || die "curl is needed to install Oh My Zsh"
		RUNZSH=no CHSH=no sh -c "$(curl -fsSL "$OMZ_INSTALL")" "" --unattended
		[[ -d $OMZ_DIR ]] || die "Oh My Zsh installation failed"
	else
		die "Verdant needs Oh My Zsh: https://ohmyz.sh"
	fi
fi
ok "Oh My Zsh in $OMZ_DIR"

ZSH_CUSTOM="${ZSH_CUSTOM:-$OMZ_DIR/custom}"

# ---------- 2. theme ----------
step "Installing the Verdant theme"
mkdir -p "$ZSH_CUSTOM/themes"
cp "$THEME_SRC" "$ZSH_CUSTOM/themes/verdant.zsh-theme"
ok "verdant${THEME_VERSION}.zsh-theme → $ZSH_CUSTOM/themes/verdant.zsh-theme"

# ---------- 3. JustTab ----------
if (( WITH_JUSTTAB )); then
	step "Installing the JustTab plugin"
	JT_DEST="$ZSH_CUSTOM/plugins/justtab"

	# Submodule not downloaded yet (repo cloned without --recursive)
	if [[ ! -f $JUSTTAB_SRC/justtab.plugin.zsh && -d $SCRIPT_DIR/.git ]] && command -v git >/dev/null 2>&1; then
		git -C "$SCRIPT_DIR" submodule update --init --quiet plugins/justtab 2>/dev/null || true
	fi

	if [[ -d $JT_DEST/.git ]] && command -v git >/dev/null 2>&1; then
		# Already a clone of JustTab: just update it
		if git -C "$JT_DEST" pull --ff-only --quiet 2>/dev/null; then
			ok "JustTab updated in $JT_DEST"
		else
			warn "Couldn't update $JT_DEST (offline or local changes), keeping it as is"
		fi
	elif [[ -f $JUSTTAB_SRC/justtab.plugin.zsh ]]; then
		mkdir -p "$JT_DEST"
		cp "$JUSTTAB_SRC/justtab.plugin.zsh" "$JUSTTAB_SRC/keywatch.c" "$JT_DEST/"
		[[ -f $JUSTTAB_SRC/README.md ]] && cp "$JUSTTAB_SRC/README.md" "$JT_DEST/"
		ok "JustTab → $JT_DEST"
	elif command -v git >/dev/null 2>&1 && git clone --quiet "$JUSTTAB_REPO" "$JT_DEST"; then
		ok "JustTab cloned in $JT_DEST"
	else
		warn "Couldn't get JustTab (no git or no network), skipping it"
		WITH_JUSTTAB=0
	fi

	if (( WITH_JUSTTAB )) && [[ $(uname) == Linux ]]; then
		if ! command -v cc >/dev/null 2>&1 || [[ ! -f /usr/include/X11/Xlib.h ]]; then
			info "Tip: with a C compiler and libX11 headers (Ubuntu: sudo apt install build-essential libx11-dev),"
			info "JustTab closes the instant you release Tab. Without them it uses the auto-repeat mode."
		fi
	fi
fi

# ---------- 4. ~/.zshrc ----------
step "Configuring ~/.zshrc"

if (( ! EDIT_ZSHRC )); then
	info "Left untouched. Add this to $ZSHRC:"
	info "  ZSH_THEME=\"verdant\""
	(( WITH_JUSTTAB )) && info "  plugins=(git justtab)"
elif [[ ! -f $ZSHRC ]]; then
	warn "$ZSHRC doesn't exist, creating a minimal one"
	{
		printf 'export ZSH="%s"\n' "$OMZ_DIR"
		printf 'ZSH_THEME="verdant"\n'
		if (( WITH_JUSTTAB )); then printf 'plugins=(git justtab)\n'; else printf 'plugins=(git)\n'; fi
		printf 'source $ZSH/oh-my-zsh.sh\n'
	} > "$ZSHRC"
	ok "$ZSHRC created"
else
	BACKUP="$ZSHRC.verdant-backup-$(date +%Y%m%d-%H%M%S)"
	cp "$ZSHRC" "$BACKUP"
	info "Backup: $BACKUP"

	TMP="$(mktemp)"
	awk -v jt="$WITH_JUSTTAB" '
		BEGIN { theme_done = 0; plug_done = 0; in_plug = 0 }
		# ZSH_THEME="..." (not commented) → verdant
		/^[[:space:]]*ZSH_THEME=/ && !theme_done {
			print "ZSH_THEME=\"verdant\""; theme_done = 1; next
		}
		# plugins=(...) on one line
		jt == 1 && /^[[:space:]]*plugins=\(.*\)/ && !plug_done {
			if ($0 !~ /[( ]justtab[ )]/) sub(/\)/, " justtab)")
			print; plug_done = 1; next
		}
		# plugins=( on several lines
		jt == 1 && /^[[:space:]]*plugins=\(/ && !plug_done {
			in_plug = 1; has_jt = 0; buf = $0; next
		}
		in_plug {
			if ($0 ~ /(^|[[:space:]])justtab([[:space:]]|\)|$)/) has_jt = 1
			if ($0 ~ /\)/) {
				print buf
				if (!has_jt) print "  justtab"
				print; in_plug = 0; plug_done = 1; next
			}
			buf = buf "\n" $0; next
		}
		# no ZSH_THEME / plugins before oh-my-zsh is sourced: add them
		/source[[:space:]]+.*oh-my-zsh\.sh/ {
			if (!theme_done) { print "ZSH_THEME=\"verdant\""; theme_done = 1 }
			if (jt == 1 && !plug_done) { print "plugins=(git justtab)"; plug_done = 1 }
		}
		{ print }
		END {
			if (!theme_done) print "ZSH_THEME=\"verdant\""
			if (jt == 1 && !plug_done) print "plugins=(git justtab)"
		}
	' "$ZSHRC" > "$TMP"
	cat "$TMP" > "$ZSHRC"
	rm -f "$TMP"
	ok "ZSH_THEME=\"verdant\""
	(( WITH_JUSTTAB )) && ok "justtab added to plugins"
fi

# ---------- 5. Nerd Font ----------
step "Nerd Font (needed for the icons)"
font_installed() {
	command -v fc-list >/dev/null 2>&1 && fc-list 2>/dev/null | grep -qi "nerd font"
}
if font_installed; then
	ok "A Nerd Font is already installed"
elif [[ $(uname) == Darwin ]]; then
	info "On macOS: brew install --cask font-jetbrains-mono-nerd-font"
elif (( WITH_FONT )) || ask "Install JetBrainsMono Nerd Font in ~/.local/share/fonts (no sudo)?"; then
	command -v curl >/dev/null 2>&1 || die "curl is needed to download the font"
	FONT_DIR="$HOME/.local/share/fonts/JetBrainsMonoNerd"
	mkdir -p "$FONT_DIR"
	curl -fsSL "$FONT_URL" | tar -xJ -C "$FONT_DIR"
	command -v fc-cache >/dev/null 2>&1 && fc-cache -f >/dev/null 2>&1 || true
	ok "JetBrainsMono Nerd Font installed"
else
	info "Skipped. Run ./install.sh --font later, or see the README."
fi

# ---------- done ----------
printf '\n%s  ✨ Verdant is installed!%s\n\n' "$MINT$BOLD" "$RESET"
info "1. In your terminal preferences, pick a Nerd Font (e.g. JetBrainsMono Nerd Font Mono)"
info "2. Reload your shell:  exec zsh"
(( WITH_JUSTTAB )) && info "3. On an empty line, hold Tab to try JustTab 🌱"
printf '\n'
