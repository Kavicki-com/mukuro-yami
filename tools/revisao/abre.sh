# abre.sh salas...: abre cada sala sem janela e conta erros (4 por vez)
G="/c/Users/aluga.com/Documents/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe"; cd /c/Users/aluga.com/Documents/mukuro-yami
um(){ e=$(timeout 40 "$G" --headless --path godot res://salas/$1.tscn --quit-after 120 2>&1 | grep -E "ERROR|WARNING" | sort | uniq -c | head -4); [ -n "$e" ] && echo "$1: $e"; true; }
for r in "$@"; do um $r & while [ $(jobs -r | wc -l) -ge 5 ]; do sleep .1; done; done; wait; echo "abertas: $#"
