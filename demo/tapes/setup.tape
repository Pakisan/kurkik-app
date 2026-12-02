# Shared by every tape: the look of the recording, and a demo shell set up off camera.
# Each tape starts with `Source demo/tapes/setup.tape`; run them from the repository's root: vhs demo/tapes/<name>.tape
Set Shell "bash"
Set FontSize 18
Set Width 1440
Set Height 860
Set Padding 24
Set Theme "Catppuccin Mocha"
Set TypingSpeed 45ms
Set CursorBlink false

Hide
Type "source demo/env.sh && cd demo && export PS1='$ ' && clear"
Enter
Sleep 500ms
Show
