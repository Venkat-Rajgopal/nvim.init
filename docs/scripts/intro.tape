# Intro video for the docs home page. Run docs/scripts/intro.sh, not this file:
# the script gives nvim a throwaway history and puts your theme and art back afterwards.
Output docs/public/intro.mp4

Require nvim
Set Shell bash
Set FontFamily "MesloLGLDZ Nerd Font"
Set FontSize 15
Set Width 1920
Set Height 1080
Set Padding 16
Set Framerate 30
Set TypingSpeed 35ms
Set CursorBlink false

Hide
# TERM=tmux-256color: with xterm-256color nvim sends truecolor as 38:2:R:G:B, which the
# recorder's xterm.js misreads (blue comes out lime).
Type 'export PS1="" COLORTERM=truecolor TERM=tmux-256color && clear && nvim -i "$INTRO_SHADA"'
Enter
Sleep 4s
Show

# The welcome screen
Sleep 2s
Screenshot docs/scripts/out/welcome.png

# Dashboard art
Type ":DashboardArt moon" Enter
Sleep 1.5s
Screenshot docs/scripts/out/art-moon.png
Type ":DashboardArt rocket" Enter
Sleep 1.5s
Type ":DashboardArt alien" Enter
Sleep 1.5s
Type ":DashboardArt owl" Enter
Sleep 1.5s

# Themes: the picker (Space t h) previews each one live; Esc goes back
Type " th"
Sleep 1s
Type "tokyo"
Sleep 1s
Down
Sleep 1s
Screenshot docs/scripts/out/picker.png
Escape
Sleep 0.3s
Escape
Sleep 0.8s

# A few themes on the full dashboard
Type ":colorscheme tokyonight-moon" Enter
Sleep 2s
Screenshot docs/scripts/out/tokyonight.png
Type ":colorscheme rose-pine-moon" Enter
Sleep 2s
Screenshot docs/scripts/out/rosepine.png
Type ":colorscheme catppuccin-latte" Enter
Sleep 2s
Screenshot docs/scripts/out/latte.png
Type ":colorscheme catppuccin-macchiato" Enter
Sleep 2s
Screenshot docs/scripts/out/end.png
