#!/bin/bash
# runs one block of experiments for one dataset, seeds 2024 to 2026
# usage: bash scripts/reproduce.sh <beauty|sports|toys|cds> [main|placement|temporal|cold]
# DRY=1 prints the commands without running them
set -e
name=$1
part=${2:-main}
case $name in
  beauty) category=Beauty digits=32 lr=0.01 ;;
  sports) category=Sports_and_Outdoors digits=16 lr=0.003 ;;
  toys) category=Toys_and_Games digits=16 lr=0.003 ;;
  cds) category=CDs_and_Vinyl digits=64 lr=0.001 ;;
  *) echo "unknown dataset: $name" >&2; exit 1 ;;
esac
case $part in
  main | placement | temporal | cold) ;;
  *) echo "unknown block: $part" >&2; exit 1 ;;
esac

data=data/$name
out=results/$name
full="--dense-w 0.3 --ema 0.99"                  # item-level loss and weight averaging
rerank="--gammas 0,2,5,10,20,40,80,160"
split="--temporal 0.8,0.9"
lightgcn=$data/lightgcn/item_emb.npy

step() { if [ -n "$DRY" ]; then echo "$*"; else "$@"; fi; }
run() { # run <name> [flags of main.py]
  local tag=$1
  shift
  for seed in 2024 2025 2026; do
    if [ -f $out/${tag}_s$seed/result.json ]; then continue; fi # finished runs are kept, so blocks can share them
    step python main.py --data $data --out $out/${tag}_s$seed --seed $seed --digits $digits --lr $lr --batch 256 "$@"
  done
}

step bash scripts/prepare_data.sh $category $name

case $part in
  main)
    run plain --no-graph
    run nograph --no-graph $full
    run ours $full --ease-ws 0,0.5,1,2 --cands 50
    step python -m scripts.summarize $out plain nograph ours --ref nograph
    ;;
  placement)
    [ -f $lightgcn ] || step python -m baselines.lightgcn --data $data
    # semantic-ID loss only, transition graph and LightGCN
    run plain --no-graph
    run pl_rerank_svd --rerank-graph $data/graph.npy $rerank
    run pl_rerank_lgcn --rerank-graph $lightgcn $rerank
    for a in 05:0.5 10:1.0; do
      run pl_codes_svd_${a%:*} --no-graph --token-graph ${a#*:}
      run pl_codes_lgcn_${a%:*} --no-graph --token-graph ${a#*:} --graph-emb $lightgcn
    done
    run svd128
    run lgcn64 --graph-emb $lightgcn
    # with the item-level loss and weight averaging, transition graph
    run nograph --no-graph $full
    run full_rerank --rerank-graph $data/graph.npy $rerank $full
    for a in 05:0.5 10:1.0; do
      run full_codes_${a%:*} --no-graph --token-graph ${a#*:} $full
      run full_both_${a%:*} --token-graph ${a#*:} $full
    done
    run ours $full
    ;;
  temporal)
    [ -f $data/graph_t.npy ] || step python -m scripts.build_graph --data $data $split --out $data/graph_t.npy
    run t_plain --no-graph $split
    run t_nograph --no-graph $split $full
    run t_ours --graph-emb $data/graph_t.npy $split $full
    step python -m scripts.summarize $out t_plain t_nograph t_ours --ref t_nograph
    ;;
  cold)
    cold="--holdout $data/holdout.npy"
    [ -f $data/holdout.npy ] || step python -m scripts.make_holdout --data $data
    step python -m scripts.build_graph --data $data $cold --out $data/graph_cold_raw.npy
    step python -m scripts.impute_graph --data $data --graph $data/graph_cold_raw.npy --cold $data/holdout.npy --out $data/graph_cold.npy
    step python -m baselines.knn --data $data --graph $data/graph_cold.npy $cold --out $out/knn_cold.json
    run c_plain --no-graph $cold
    run c_nograph --no-graph $full $cold
    run c_ours --graph-emb $data/graph_cold.npy $full $cold --slots 1,2,3,5
    ;;
esac
