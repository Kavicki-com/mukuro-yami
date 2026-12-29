# pega.sh nome1 nome2...: os N downloads mais novos, do mais antigo ao mais novo, viram docs/gemini/animacoes/lote2/<nome>.jpeg; monta prova
S="C:/Users/aluga.com/Documents/mukuro-yami/build/revisao"; A=/c/Users/aluga.com/Documents/mukuro-yami/docs/gemini/animacoes/lote2; n=$#; I=""; i=0
F=($(ls -tr /c/Users/aluga.com/Downloads/Gemini*.jpeg | tail -$n)); touch -a "/c/Users/aluga.com/Documents/mukuro-yami/tools/sprites2d/lote2_dados/feitos.txt"
for f in ${F[@]}; do grep -q "$(basename $f)" "/c/Users/aluga.com/Documents/mukuro-yami/tools/sprites2d/lote2_dados/feitos.txt" && { echo "JA USADO $f"; exit 1; }; done
for k in "$@"; do f=${F[$i]}; cp $f $A/$k.jpeg; echo "$(basename $f) $k" >> "/c/Users/aluga.com/Documents/mukuro-yami/tools/sprites2d/lote2_dados/feitos.txt"; ls -la --time-style=+%H:%M:%S $f | awk '{print $6}'; ffmpeg -v error -y -i $f -vf "scale=1000:558" -frames:v 1 -update 1 "$S/l2/v$i.png"; I="$I -i $S/l2/v$i.png"; i=$((i+1)); done
[ $n -gt 1 ] && ffmpeg -v error -y $I -filter_complex vstack=$n -frames:v 1 -update 1 "$S/l2/n.png" || cp "$S/l2/v0.png" "$S/l2/n.png"
