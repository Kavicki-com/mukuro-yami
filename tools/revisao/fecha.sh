# fecha.sh regiao "titulo": planta, abre salas, confere, commit e push
S="C:/Users/aluga.com/Documents/mukuro-yami/build/revisao"; cd /c/Users/aluga.com/Documents/mukuro-yami; r=$1
grep -q "'$r'\]\|'$r'," <(grep "const REMONTADAS" tools/planta_godot.js) || sed -i "s/^\(const REMONTADAS = \[.*\)\];/\1, '$r'];/" tools/planta_godot.js
node tools/planta_godot.js | grep -A9 "Avisos\|ERRO"
"/c/Users/aluga.com/Documents/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe" --headless --path godot --import 2>&1 | grep ERROR | head -3
bash tools/revisao/abre.sh $(ls godot/salas | grep -E "^$r[0-9]+" | sed 's/.tscn//') > $S/abre.txt 2>&1; grep -v "resources still in use\|ObjectDB instances" $S/abre.txt
if grep -E "ERROR" $S/abre.txt | grep -qv "resources still in use"; then echo "TEM ERRO, nao enviei"; exit 1; fi
git add -A . 2>/dev/null; printf '%s\n\nCo-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>\nClaude-Session: https://claude.ai/code/session_01J8LAHTZ3ztg7jN9VvtgozV\n' "$2" | git commit -q -F - ; git log --oneline -1; git push origin godot 2>&1 | tail -1
