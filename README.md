# Graph-TIGER

Semantic-ID generative recommenders such as TIGER and RPG give each item a short code built from its text and predict the next item's code. The codes do not record which items users interact with together. This repository studies **where that collaborative signal, represented as a graph, should enter** such a recommender, and contains Graph-TIGER: an RPG-style decoder with a gated transition-graph input, an item-level loss and weight averaging.

<div align="center">
<img src="asset/overview.png" width="100%" alt="The graph can re-rank the scores (A), enter the semantic IDs (B), or enter the decoder input through a gate (C)."/>
</div>

[Results](#results) · [Quick start](#quick-start) · [Reproducing the experiments](#reproducing-the-experiments) · [Options](#options) · [Code](#code)

## Graph-TIGER

- **Collaborative input.** Each item has a 128-d vector from a truncated SVD of the item-item transition graph, built from training prefixes only. It enters the decoder through a learned gate, `x = e + sigmoid(W[e; g] + b) * P g`, where `e` is the item's code embedding and `g` the graph vector. The codes stay text-only.
- **Item-level loss.** Next to the per-digit losses, a softmax over 4,096 sampled items on the cosine between the sequence state and the item vector. At scoring time its log-probability is added with a weight chosen on validation.
- **Weight averaging** with an exponential moving average (0.99).

## Results

Amazon Reviews 2014, 5-core, leave-one-out, all items ranked. Test Recall@10 / NDCG@10. Our rows are means over 3 seeds. Published rows are quoted from the papers and were not re-run; they may differ in text encoder and decoding.

| | Beauty | Sports | Toys | CDs |
|---|---|---|---|---|
| TIGER (published) | .0648 / .0384 | .0400 / .0225 | .0712 / .0432 | .0748 / .0411 |
| RPG (published) | .0809 / .0464 | .0463 / .0263 | .0869 / .0490 | .0735 / .0415 |
| DiffGRM (published) | .0876 / .0502 | .0550 / .0305 | .0834 / .0524 | .0550 / .0293 |
| ACERec (published) | .0856 / .0513 | .0494 / .0287 | .0940 / **.0591** | .0800 / .0451 |
| TopoGR (published) | .0883 / **.0522** | **.0554 / .0314** | **.0995** / .0588 | .0783 / .0445 |
| Plain (our base, no graph) | .0699 / .0411 | .0415 / .0237 | .0790 / .0461 | .0712 / .0405 |
| No graph (item loss + averaging) | .0790 / .0456 | .0498 / .0278 | .0878 / .0498 | .0893 / .0484 |
| **Graph-TIGER** | **.0925 / .0522** | .0527 / .0290 | .0952 / .0514 | **.1035 / .0566** |

Against the best published values, Graph-TIGER is ahead in Recall@10 on Beauty and in all metrics on CDs, level on the other Beauty metrics, and behind on Sports and Toys.

### What the experiments show

- **The graph input helps under leave-one-out.** It adds 5.8 to 17.1% Recall@10 over the same model without it.
- **No placement is best in every setting.** The gated input is the strongest on Beauty. On Sports and Toys, validation prefers the graph inside the semantic IDs, although with the item-level loss and averaging no alternative is significantly better than the gate on test. Graph-TIGER uses the gate on all datasets.
- **The gain depends on the split.** Under a global time split the graph changes Recall@10 by +21.7% on Beauty, +14.2% on Toys and -12.4% on Sports.
- **New items remain hard.** Items without training interactions rarely reach the top 10, and a simple neighbour rule ranks them better than the model.

All tables, significance tests, the settings chosen on Beauty and further limits: [docs/RESULTS.md](docs/RESULTS.md). Evaluation protocol: [docs/PROTOCOL.md](docs/PROTOCOL.md). One row per run: [docs/runs.csv](docs/runs.csv).

## Quick start

Linux, Python 3.12 and one NVIDIA GPU (we used an L40S).

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
bash scripts/prepare_data.sh Beauty beauty
python main.py --data data/beauty --out results/beauty/ours_s2024 \
    --digits 32 --lr 0.01 --batch 256 --dense-w 0.3 --ema 0.99 --seed 2024
```

`prepare_data.sh` downloads the 5-core reviews and metadata into `data/beauty/`, embeds the item text with Sentence-T5-base and builds the transition graph. A Beauty run trains in under 10 minutes on an idle L40S; CDs takes several hours. Every run writes `result.json` and the per-user ranks to its output folder.

## Reproducing the experiments

Each command prepares the data if needed and runs seeds 2024 to 2026. Finished runs are skipped.

```bash
bash scripts/reproduce.sh beauty main         # Plain, No graph, Graph-TIGER
bash scripts/reproduce.sh beauty placement    # the three placements, both graphs
bash scripts/reproduce.sh beauty temporal     # global time split
bash scripts/reproduce.sh beauty cold         # held-out items
```

| Dataset | Name | Digits | Learning rate | Blocks in our results |
|---|---|---:|---:|---|
| Beauty | `beauty` | 32 | 0.01 | main, placement, temporal, cold |
| Sports and Outdoors | `sports` | 16 | 0.003 | main, placement, temporal |
| Toys and Games | `toys` | 16 | 0.003 | main, placement, temporal |
| CDs and Vinyl | `cds` | 64 | 0.001 | main |

Digits and learning rate follow RPG. Set `DRY=1` to print the commands without running them. Compare runs and test against published values with:

```bash
python -m scripts.summarize results/beauty plain nograph ours --ref nograph
python -m scripts.claims results/beauty beauty ours
```

## Options

| Variant | Flags of `main.py` |
|---|---|
| Plain | `--no-graph` |
| No graph | `--no-graph --dense-w 0.3 --ema 0.99` |
| Graph-TIGER | `--dense-w 0.3 --ema 0.99` |
| A: re-rank with the graph | `--rerank-graph data/beauty/graph.npy --gammas 0,2,5,10,20,40,80,160` |
| B: graph inside the semantic IDs | `--no-graph --token-graph 1.0` |
| B + C | `--token-graph 1.0` |
| LightGCN as the graph | `--graph-emb data/beauty/lightgcn/item_emb.npy` after `python -m baselines.lightgcn --data data/beauty` (equal size: add `--dim 128 --out data/beauty/lightgcn128`) |

| Extra | Flags |
|---|---|
| EASE ensemble | `--ease-ws 0,0.5,1,2` |
| Re-score only the top-K items | `--cands 50` |
| Global time split | `--temporal 0.8,0.9` |
| Held-out items | `--holdout data/beauty/holdout.npy` |
| Reserved new-item slots (needs one of the two splits) | `--slots 1,2,3` |
| Graph window or size | `python -m scripts.build_graph --window 1 --dim 64 --out <file>`, then `--graph-emb <file>` |

**Refreshing a time-split model.** Train it with `--temporal 0.8,0.9 --graph-emb data/beauty/graph_t.npy --save <weights>` (the `temporal` block above builds that graph). Then build a graph that includes the validation window and is rotated onto the old one, and fine-tune:

```bash
python -m scripts.build_graph --data data/beauty --temporal 0.8,0.9 --train-end test \
    --align-to data/beauty/graph_t.npy --out data/beauty/graph_t_aligned.npy
python main.py --data data/beauty --out results/beauty/t_ft_s2024 --digits 32 --seed 2024 \
    --temporal 0.8,0.9 --train-end test --init <weights> --graph-emb data/beauty/graph_t_aligned.npy \
    --dense-w 0.3 --ema 0.99 --lr 0.003 --epochs 5 --warmup 0 --no-select --beta-fixed <beta of the first run>
```

Baselines: `python -m baselines.ease|sasrec|knn --data data/beauty --out <path>`.

## Code

```
main.py            train, select on validation, evaluate, write results
src/               data and splits, item codes, graph, model, scoring, trainer, evaluator
baselines/         EASE, SASRec, nearest-neighbour rules, LightGCN
scripts/           data preparation, graphs, reproduction, significance and summary tables
docs/              results, evaluation protocol, one row per run
asset/             figures
```

`data/`, `results/`, `logs/` and `ckpt/` stay local and are git-ignored.

## Acknowledgements

The item tokenizer and decoder follow [RPG](https://github.com/facebookresearch/RPG_KDD2025), and the item-text preprocessing in `scripts/embed_items.py` follows its official code, which is released under CC BY-NC 4.0. The data is the Amazon Reviews 2014 collection (McAuley et al., SIGIR 2015; He and McAuley, WWW 2016). LightGCN is by He et al. (SIGIR 2020).

## License

[CC BY-NC 4.0](LICENSE): reuse with attribution, for non-commercial purposes.