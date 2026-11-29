<div align="center">

# 🌿 Verdant Theme

**A clean and colorful Oh My Zsh theme.**


</div>

## ✨ About

Verdant is a custom Zsh theme for [Oh My Zsh](https://ohmyz.sh/), designed to give your terminal a clean look with colorful prompt elements.

### Features

- 🌸 **Sakura / mint color palette** for the prompt, Git branch and exit codes
- 🍃 **A little leaf at the start of the prompt**, before your user name (it turns pink when the last command failed)
- ↳ **Compact history**: once a command is sent, its big two-line header shrinks to a single `↳ 🍃 command` line, so your terminal stays clean
- 🌱 **A blank line above the current prompt** to separate it from the previous output; it disappears as soon as the command is sent
- 📁 **`ls` with icons**: every file and folder gets an icon matching its type (C, headers, Python, Makefile, images, archives, `.git`, `goinfre`…), in plain `ls`, `ls -a`, `ls -l`, `ls -la`, `ls -lah`
- 🐍 **Active Python environment** shown after the Git branch, e.g. `( .venv)` (virtualenv, venv, conda)
- 🧩 **Comes with [JustTab](https://github.com/HorusExE69/JustTab)**: hold Tab on an empty line to peek at the current folder
- 🌳 **`tree` with icons**: the same icons in `tree`, `tree -a`, `tree -L 2`… (needs `tree` installed)

## 📸 Preview

Here's what Verdant looks like in a real terminal:

![Verdant Theme running in a terminal](assets/preview.png)

## ⚙️ Options

Add any of these to your `~/.zshrc`, **before** the line `source $ZSH/oh-my-zsh.sh`:

```bash
VERDANT_LEAF="🌿"               # use an emoji leaf instead of the Nerd Font one
VERDANT_ARROW="❯"               # change the arrow used for old commands
VERDANT_TRANSIENT_PROMPT=false  # keep the full header on every old command
VERDANT_LS_ICONS=false          # keep the normal ls and tree
VERDANT_NEWLINE=false           # no blank line above the current prompt
VERDANT_VENV=false              # hide the active Python environment
```

> `ls` options other than `-a`, `-A`, `-l`, `-h` and `-1` (for example `-t`, `-R`, `-S`) fall back to the normal `ls`. When the output is piped (`ls | grep …`, `tree | less`), the normal `ls` / `tree` is used too, so scripts are never affected.

## 🚀 Installation

### Quick install (recommended)

```bash
git clone --recursive https://github.com/HorusExE69/verdant-theme.git
cd verdant-theme
./install.sh
exec zsh
```

The installer:

- checks that **Zsh** is there and installs **Oh My Zsh** if needed (it asks first)
- copies the theme to `~/.oh-my-zsh/custom/themes/verdant.zsh-theme`
- installs the **[JustTab](https://github.com/HorusExE69/JustTab)** plugin (bundled in `plugins/justtab`)
- sets `ZSH_THEME="verdant"` and adds `justtab` to your `plugins=(…)` in `~/.zshrc` (a backup is saved next to it first)
- offers to install a Nerd Font without `sudo`

Options: `--no-justtab` (theme only), `--no-zshrc` (don't touch `~/.zshrc`), `--font` (install the Nerd Font without asking), `-y` (yes to everything). Run `./install.sh` again any time to update.

### 🧩 JustTab, included

**[JustTab](https://github.com/HorusExE69/JustTab)** is a companion plugin: on an empty line, **hold Tab** to see the current folder in a panel under your prompt, with Verdant's colors and icons; release Tab and it's gone. It lives in its own repository and is linked here as a git submodule in `plugins/justtab`. To get its latest version inside this repo:

```bash
git submodule update --remote plugins/justtab
```

### Manual install

<details>
<summary>Prefer doing it by hand? Click here.</summary>

1. Install [Oh My Zsh](https://ohmyz.sh/) if you don't have it:

   ```bash
   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
   ```

2. Copy the theme:

   ```bash
   mkdir -p ~/.oh-my-zsh/custom/themes
   cp verdant-theme/verdant3.1.zsh-theme ~/.oh-my-zsh/custom/themes/verdant.zsh-theme
   ```

3. (Optional) Install JustTab:

   ```bash
   git clone https://github.com/HorusExE69/JustTab.git ~/.oh-my-zsh/custom/plugins/justtab
   ```

4. In `~/.zshrc`, set:

   ```bash
   ZSH_THEME="verdant"
   plugins=(git justtab)
   ```

5. Reload your shell: `exec zsh`

</details>

### 5. Terminal Customization

Please note that Verdant only customizes your **Zsh prompt** (colors, symbols, Git information, etc.). It cannot change your terminal's background, cursor shape, cursor color, font, transparency or window appearance.

These settings depend on your terminal emulator and must be configured separately in its **Preferences / Appearance settings**. For the best experience, we recommend using a dark background, a compatible Nerd Font and a pink & mint-green color palette to match Verdant.

### 6. Install a Nerd Font (required for the icons)

The `ls` icons and the leaf are [Nerd Font](https://www.nerdfonts.com/) glyphs. Without one, you'll see empty squares. No `sudo` needed (works on 42 computers):

```bash
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
curl -fLO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
tar -xf JetBrainsMono.tar.xz && rm JetBrainsMono.tar.xz
fc-cache -f
```

Then pick **JetBrainsMono Nerd Font** in your terminal's preferences (GNOME Terminal: *Preferences → Profile → Custom font*). On macOS: `brew install --cask font-jetbrains-mono-nerd-font`.