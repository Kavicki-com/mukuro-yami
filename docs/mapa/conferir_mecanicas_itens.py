#!/usr/bin/env python3
"""Confere Partes 2/3 contra o mapa aprovado. Sai !=0 se algo falhar."""
import csv, os, sys
D = os.path.dirname(os.path.abspath(__file__))
salas = {r['id']: r for r in csv.DictReader(open(f'{D}/mapa_salas.csv', encoding='utf-8'))}
REGIOES = ['Estrada de Kyoto','Bambuzal','Vila dos arrozais','Casa de chá','Ponte da névoa',
           'Osaka','Kobe / Himeji','Okayama / Onomichi','Iwakuni','Miyajima','Fukuoka']
RENDA = [240,300,360,420,480,1100,1200,1300,1400,1000,1600]  # ver mecanicas_mapa.md
ACUM = []
s = 0
for v in RENDA: s += v; ACUM.append(s)

erros = []
def load(name): return list(csv.DictReader(open(f'{D}/{name}', encoding='utf-8')))
def sala_ok(sid, ctx):
    if sid not in salas: erros.append(f'{ctx}: sala inexistente {sid}')

poderes = load('mecanicas_poderes.csv')
assert len(poderes) == 5, 'devem ser 5 poderes'
for p in poderes:
    sala_ok(p['sala_id'], p['id'])
    for campo in ['nome','nome_jp','descricao','botao','custo_folego','recarga',
                  'obstaculos_que_vence','uso_em_combate']:
        if not p[campo].strip(): erros.append(f"{p['id']}: campo vazio {campo}")

expl = load('mecanicas_exploracao.csv')
for e in expl:
    for sid in e['salas'].split(): sala_ok(sid, e['id'])

arte = open(f'{D}/itens_arte.md', encoding='utf-8').read()
arquivos = ['itens_amuletos.csv','itens_progresso.csv','itens_tecnicas.csv',
            'itens_chaves.csv','itens_colecionaveis.csv']
todos = []
for a in arquivos:
    for it in load(a):
        todos.append(it)
        sala_ok(it['onde'], it['id'])
        if it['obrigatorio'] != 'nao': erros.append(f"{it['id']}: marcado obrigatório")
        preco = int(it['preco_prata'])
        if preco:
            regiao = salas[it['onde']]['regiao']
            teto = ACUM[REGIOES.index(regiao)]
            if preco > teto:
                erros.append(f"{it['id']}: preço {preco} > acumulado {teto} até {regiao}")

amu = [i for i in todos if i['tipo'].startswith('amuleto')]
sin = [i for i in todos if i['tipo'] == 'sinergia']
if len(amu) != 20: erros.append(f'amuletos: {len(amu)} != 20')
if len(sin) != 2: erros.append(f'sinergias: {len(sin)} != 2')
for a in amu:
    if not (1 <= int(a['custo']) <= 3): erros.append(f"{a['id']}: entalhes fora de 1-3")
    if '???' in a['efeito'] or not a['efeito'].strip(): erros.append(f"{a['id']}: sem efeito")
secretas = {'KY11':'am_magatama','BB11':'am_wave','VI11':'am_kitsune','CH11':'am_bell',
            'PO11':'am_ema','OS11':'am_beads','KO11':'am_gourd','ON11':'am_koi','IW11':'am_comb'}
por_id = {i['id']: i for i in todos}
for sala, aid in secretas.items():
    if por_id[aid]['onde'] != sala: erros.append(f'{aid}: fora da secreta {sala}')

tec_existentes = {'tsubame':150,'senko':250,'kabuto':300,'kaeshi':400,'kaiten':600}
for tid, preco in tec_existentes.items():
    if int(por_id[tid]['preco_prata']) != preco: erros.append(f'{tid}: preço alterado')
novas_tec = [i for i in todos if i['tipo'] == 'técnica nova']
if len(novas_tec) != 6: erros.append(f'técnicas novas: {len(novas_tec)} != 6')

# arte nova listada: ids novos (sem os que já têm asset no repo)
ja_tem_arte = {'am_omamori','am_tsuru','am_firefly','am_magatama','am_wave','am_kitsune',
               'am_bell','am_ema','am_beads','am_gourd','am_koi','am_comb',
               'tsubame','senko','kabuto','kaeshi','kaiten'}
for it in todos:
    if it['id'] in ja_tem_arte or it['tipo'] == 'sinergia': continue
    base = it['id'].rstrip('0123456789_')
    chave = {'frag_vida':'frag_vida','frag_folego':'frag_folego','onigiri_extra':'onigiri_extra',
             'entalhe':'entalhe','jizo':'jizo','ema':'ema_colecionavel'}.get(base, it['id'])
    if chave not in arte: erros.append(f"{it['id']}: arte nova não listada ({chave})")

print(f'salas no mapa: {len(salas)} | poderes: {len(poderes)} | exploração: {len(expl)} | '
      f'itens: {len(todos)} (amuletos {len(amu)}, sinergias {len(sin)})')
print('acumulado por região:', dict(zip(REGIOES, ACUM)))
if erros:
    print('FALHOU:'); [print(' -', e) for e in erros]; sys.exit(1)
print('CONFERÊNCIA OK: salas existem, nenhum amuleto obrigatório, preços compráveis '
      'com a renda acumulada até a região da venda, arte nova listada.')
