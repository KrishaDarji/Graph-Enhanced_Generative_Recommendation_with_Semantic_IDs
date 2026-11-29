# Results

Test results from the verified pipeline (preprocessing checked to be identical to RPG's official code). All items are ranked, ties count against the model. Protocol and significance rules: [PROTOCOL.md](PROTOCOL.md). Every run behind these tables is a row of [runs.csv](runs.csv).

## 1. Main comparison (leave-one-out, R@5 / N@5 / R@10 / N@10)

| Model (seeds in brackets) | Beauty | Sports | Toys | CDs |
|---|---|---|---|---|
| SASRec (ours, full softmax) | .0462 / .0274 / .0722 / .0358 (3) | .0236 / .0131 / .0387 / .0179 (3) | .0472 / .0302 / .0672 / .0366 (3) | .0485 / .0273 / .0809 / .0377 (3) |
| EASE (ours) | .0303 / .0195 / .0501 / .0258 | .0235 / .0150 / .0383 / .0198 | .0356 / .0233 / .0548 / .0294 | - |
| TIGER (published) | .0454 / .0321 / .0648 / .0384 | .0264 / .0181 / .0400 / .0225 | .0521 / .0371 / .0712 / .0432 | .0492 / .0329 / .0748 / .0411 |
| RPG (published) | .0550 / .0381 / .0809 / .0464 | .0314 / .0216 / .0463 / .0263 | .0592 / .0401 / .0869 / .0490 | .0498 / .0338 / .0735 / .0415 |
| DiffGRM (published) | .0603 / .0414 / .0876 / .0502 | .0363 / .0245 / .0550 / .0305 | .0618 / .0455 / .0834 / .0524 | .0348 / .0228 / .0550 / .0293 |
| ACERec (published) | .0610 / .0433 / .0856 / .0513 | .0341 / .0238 / .0494 / .0287 | .0698 / .0514 / .0940 / .0591 | .0547 / .0370 / .0800 / .0451 |
| TopoGR (published) | .0620 / .0439 / .0883 / .0522 | .0374 / .0258 / .0554 / .0314 | .0712 / .0497 / .0995 / .0588 | .0531 / .0364 / .0783 / .0445 |
| RPG official code, Sentence-T5, our run | .0493 / .0346 / .0718 / .0418 (3) | .0283 / .0196 / .0423 / .0241 (3) | .0546 / .0379 / .0793 / .0459 (3) | - |
| Plain (our base, no graph) | .0487 / .0343 / .0699 / .0411 (3) | .0278 / .0193 / .0415 / .0237 (3) | .0542 / .0381 / .0790 / .0461 (3) | .0488 / .0332 / .0712 / .0405 (3) |
| No graph (item loss + EMA) | .0542 / .0376 / .0790 / .0456 (3) | .0331 / .0225 / .0498 / .0278 (3) | .0592 / .0405 / .0878 / .0498 (3) | .0586 / .0385 / .0893 / .0484 (3) |
| **Graph-TIGER** | .0616 / .0422 / .0925 / .0522 (3) | .0356 / .0235 / .0527 / .0290 (3) | .0629 / .0410 / .0952 / .0514 (3) | .0691 / .0455 / .1035 / .0566 (3) |
| Graph-TIGER + EASE (ensemble) | .0624 / .0429 / .0929 / .0527 | .0378 / .0254 / .0565 / .0315 | .0630 / .0415 / .0962 / .0522 | - |

## 2. Significance (paired bootstrap over users, seed-averaged; n.s. = 95% interval includes 0)

| Dataset | Comparison | Seeds | R@5 | N@5 | R@10 | N@10 |
|---|---|---|---|---|---|---|
| Beauty | Graph-TIGER vs Plain | 3 | +26.5% | +22.9% | +32.5% | +26.8% |
| Beauty | Graph-TIGER vs No graph | 3 | +13.6% | +12.2% | +17.1% | +14.4% |
| Beauty | No graph vs Plain | 3 | +11.4% | +9.6% | +13.1% | +10.8% |
| Sports | Graph-TIGER vs Plain | 3 | +27.9% | +21.7% | +26.8% | +22.3% |
| Sports | Graph-TIGER vs No graph | 3 | +7.5% | +4.7% | +5.8% | +4.3% |
| Sports | No graph vs Plain | 3 | +19.0% | +16.2% | +19.9% | +17.3% |
| Toys | Graph-TIGER vs Plain | 3 | +16.1% | +7.5% | +20.6% | +11.6% |
| Toys | Graph-TIGER vs No graph | 3 | +6.2% | +1.1% (n.s.) | +8.4% | +3.4% |
| Toys | No graph vs Plain | 3 | +9.3% | +6.3% | +11.3% | +7.9% |
| CDs | Graph-TIGER vs Plain | 3 | +41.5% | +36.9% | +45.3% | +39.9% |
| CDs | Graph-TIGER vs No graph | 3 | +17.9% | +18.2% | +15.9% | +17.0% |
| CDs | No graph vs Plain | 3 | +20.1% | +15.9% | +25.3% | +19.5% |

**Against the best published value per metric** (bootstrap interval of our seed-averaged metric; published values treated as exact):

| Dataset | R@5 | N@5 | R@10 | N@10 |
|---|---|---|---|---|
| Beauty | -0.7% n.s. (TopoGR) | -3.9% n.s. (TopoGR) | +4.8% above (TopoGR) | -0.1% n.s. (TopoGR) |
| Sports | -4.7% below (TopoGR) | -8.9% below (TopoGR) | -4.9% below (TopoGR) | -7.6% below (TopoGR) |
| Toys | -11.7% below (TopoGR) | -20.2% below (ACERec) | -4.3% below (TopoGR) | -12.9% below (ACERec) |
| CDs | +26.3% above (ACERec) | +23.0% above (ACERec) | +29.4% above (ACERec) | +25.5% above (ACERec) |

## 3. Ablation: every combination of the three components (Beauty, R@10 / N@10)

| Added to the base model | Without graph (seeds) | With transition graph, 128-d (seeds) |
|---|---|---|
| none | 0.0699 / 0.0411 (3) | 0.0878 / 0.0493 (3) |
| item loss | 0.0779 / 0.0448 (3) | 0.0919 / 0.0512 (3) |
| EMA | 0.0715 / 0.0420 (3) | 0.0905 / 0.0510 (3) |
| item loss + EMA | 0.0790 / 0.0456 (3) | 0.0925 / 0.0522 (3) |

## 4. The two graphs as gated inputs at equal size (Beauty, test R@10 / N@10, validation N@10 in brackets)

| Setting | Transition graph | User-item graph (LightGCN) |
|---|---|---|
| gate only, 64-d | 0.0834 / 0.0473 [0.0605] (3) | 0.0819 / 0.0482 [0.0619] (3) |
| gate only, 128-d | 0.0878 / 0.0493 [0.0623] (3) | 0.0835 / 0.0491 [0.0629] (3) |
| 128-d + EMA | 0.0905 / 0.0510 [0.0634] (3) | 0.0845 / 0.0500 [0.0641] (3) |
| 128-d + item loss 0.1 + EMA | 0.0922 / 0.0512 [0.0633] (3) | 0.0846 / 0.0481 [0.0592] (3) |
| 128-d + item loss 0.3 + EMA | 0.0925 / 0.0522 [0.0642] (3) | 0.0814 / 0.0447 [0.0565] (3) |

With the gate alone the two graphs are close (64-d tie; at 128-d the transition graph leads on R@10 only, and validation N@10 slightly favours LightGCN). The fair comparison lets each graph choose its own training recipe on validation N@10 (rows 3 to 5). Picks: Transition graph: item loss 0.3 + EMA, test 0.0925 / 0.0522 (3 seeds); LightGCN: EMA only, test 0.0845 / 0.0500 (3 seeds).

## 5. Where the graph enters (R@10 / N@10 on test, validation N@10 in brackets, seeds in parentheses)

**Semantic-ID loss only, transition graph**

| Placement | Beauty | Sports | Toys |
|---|---|---|---|
| no graph | 0.0699 / 0.0411 [0.0561] (3) | 0.0415 / 0.0237 [0.0326] (3) | 0.0790 / 0.0461 [0.0594] (3) |
| A: re-rank the scores | 0.0811 / 0.0467 [0.0611] (3) | 0.0465 / 0.0260 [0.0346] (3) | 0.0887 / 0.0508 [0.0628] (3) |
| B: inside the IDs, weight 0.5 | 0.0803 / 0.0466 [0.0603] (3) | 0.0481 / 0.0266 [0.0358] (3) | 0.0840 / 0.0482 [0.0635] (3) |
| B: inside the IDs, weight 1.0 | 0.0832 / 0.0478 [0.0607] (3) | 0.0490 / 0.0272 [0.0368] (3) | 0.0870 / 0.0487 [0.0640] (3) |
| C: gated input | 0.0878 / 0.0493 [0.0623] (3) | 0.0485 / 0.0265 [0.0335] (3) | 0.0865 / 0.0459 [0.0581] (3) |

**Semantic-ID loss only, LightGCN 64-d**

| Placement | Beauty | Sports | Toys |
|---|---|---|---|
| A: re-rank the scores | 0.0770 / 0.0442 [0.0587] (3) | 0.0446 / 0.0251 [0.0337] (3) | 0.0856 / 0.0490 [0.0607] (3) |
| B: inside the IDs, weight 0.5 | 0.0767 / 0.0444 [0.0597] (3) | 0.0460 / 0.0256 [0.0347] (3) | 0.0829 / 0.0476 [0.0618] (3) |
| B: inside the IDs, weight 1.0 | 0.0774 / 0.0442 [0.0600] (3) | 0.0446 / 0.0243 [0.0337] (3) | 0.0790 / 0.0450 [0.0600] (3) |
| C: gated input | 0.0819 / 0.0482 [0.0619] (3) | 0.0421 / 0.0229 [0.0309] (3) | 0.0774 / 0.0407 [0.0543] (3) |

**With item loss and EMA, transition graph**

| Placement | Beauty | Sports | Toys |
|---|---|---|---|
| no graph | 0.0790 / 0.0456 [0.0613] (3) | 0.0498 / 0.0278 [0.0358] (3) | 0.0878 / 0.0498 [0.0627] (3) |
| A: re-rank the scores | 0.0851 / 0.0485 [0.0635] (3) | 0.0522 / 0.0288 [0.0368] (3) | 0.0908 / 0.0515 [0.0638] (3) |
| B: inside the IDs, weight 0.5 | 0.0870 / 0.0495 [0.0637] (3) | 0.0533 / 0.0291 [0.0382] (3) | 0.0921 / 0.0515 [0.0656] (3) |
| B: inside the IDs, weight 1.0 | 0.0888 / 0.0502 [0.0638] (3) | 0.0535 / 0.0291 [0.0382] (3) | 0.0931 / 0.0516 [0.0651] (3) |
| C: gated input (Graph-TIGER) | 0.0925 / 0.0522 [0.0642] (3) | 0.0527 / 0.0290 [0.0363] (3) | 0.0952 / 0.0514 [0.0632] (3) |
| B + C, weight 0.5 | 0.0921 / 0.0512 [0.0639] (3) | 0.0537 / 0.0291 [0.0362] (3) | 0.0945 / 0.0510 [0.0634] (3) |
| B + C, weight 1.0 | 0.0898 / 0.0502 [0.0620] (3) | 0.0526 / 0.0286 [0.0350] (3) | 0.0931 / 0.0497 [0.0616] (3) |

**With item loss and EMA, each alternative against the gated input** (paired bootstrap):

| Dataset | Comparison | Seeds | R@5 | N@5 | R@10 | N@10 |
|---|---|---|---|---|---|---|
| Beauty | A vs C | 3 | -6.6% | -6.0% | -8.0% | -6.9% |
| Beauty | B 0.5 vs C | 3 | -4.3% | -4.1% | -5.9% | -5.0% |
| Beauty | B 1.0 vs C | 3 | -3.1% | -3.3% | -4.1% | -3.8% |
| Beauty | B+C 0.5 vs C | 3 | -0.3% (n.s.) | -2.2% | -0.5% (n.s.) | -1.9% |
| Beauty | B+C 1.0 vs C | 3 | -1.1% (n.s.) | -3.3% | -2.9% | -3.8% |
| Sports | A vs C | 3 | -3.4% (n.s.) | -1.7% (n.s.) | -0.9% (n.s.) | -0.6% (n.s.) |
| Sports | B 0.5 vs C | 3 | -1.2% (n.s.) | -1.0% (n.s.) | +1.2% (n.s.) | +0.3% (n.s.) |
| Sports | B 1.0 vs C | 3 | -2.2% (n.s.) | -2.0% (n.s.) | +1.7% (n.s.) | +0.2% (n.s.) |
| Sports | B+C 0.5 vs C | 3 | -1.2% (n.s.) | -1.3% (n.s.) | +1.9% (n.s.) | +0.5% (n.s.) |
| Sports | B+C 1.0 vs C | 3 | -2.3% (n.s.) | -2.6% (n.s.) | -0.1% (n.s.) | -1.3% (n.s.) |
| Toys | A vs C | 3 | -1.7% (n.s.) | +2.7% (n.s.) | -4.7% | +0.0% (n.s.) |
| Toys | B 0.5 vs C | 3 | +0.2% (n.s.) | +2.9% (n.s.) | -3.3% | +0.2% (n.s.) |
| Toys | B 1.0 vs C | 3 | +0.4% (n.s.) | +2.4% (n.s.) | -2.2% (n.s.) | +0.3% (n.s.) |
| Toys | B+C 0.5 vs C | 3 | -0.4% (n.s.) | -0.7% (n.s.) | -0.8% (n.s.) | -0.9% (n.s.) |
| Toys | B+C 1.0 vs C | 3 | -3.2% | -4.1% | -2.3% | -3.4% |

No placement is best in every setting. The weight in B is chosen on validation N@10. With item loss and EMA, the gated input is ahead on Beauty; on Sports and Toys no alternative is significantly better than it on a test metric, although validation N@10 prefers B there. Graph-TIGER keeps the gated input, chosen on Beauty, on all datasets.

## 6. Temporal split (global time cut, 3 seeds, test R@10 / N@10)

| Dataset | Plain | No graph | Graph-TIGER | EASE | vs No graph (R@10, N@10) | vs Plain (R@10, N@10) |
|---|---|---|---|---|---|---|
| Beauty | 0.0180 / 0.0088 | 0.0190 / 0.0092 | 0.0231 / 0.0113 | 0.0215 / 0.0116 | +21.7%, +22.9% | +28.1%, +27.3% |
| Sports | 0.0210 / 0.0107 | 0.0253 / 0.0126 | 0.0222 / 0.0107 | 0.0243 / 0.0128 | -12.4%, -15.0% | +5.6% (n.s.), -0.6% (n.s.) |
| Toys | 0.0204 / 0.0101 | 0.0216 / 0.0102 | 0.0246 / 0.0110 | 0.0215 / 0.0122 | +14.2%, +7.9% (n.s.) | +20.5%, +8.7% (n.s.) |

**Unseen items.** Reserving k of the top 10 for the best unseen items by content similarity (temporal split, 3 seeds, overall R@10):

| Dataset | k=0 | k=1 | k=2 | k=3 |
|---|---|---|---|---|
| Beauty | 0.0231 | 0.0254 | 0.0272 | 0.0291 |
| Sports | 0.0222 | 0.0215 | 0.0214 | 0.0207 |
| Toys | 0.0246 | 0.0271 | 0.0293 | 0.0291 |

**Refresh** (3 seeds, R@10 / N@10). The fine-tuned and retrained models also see the validation window; the stale one does not. The retrain stops after a fixed number of epochs without validation selection, so it is a reference point, not an upper bound.

| Dataset | Stale | Graph swap only | Fine-tune 5 epochs | Full retrain |
|---|---|---|---|---|
| Beauty | 0.0231 / 0.0113 | 0.0303 / 0.0138 | 0.0565 / 0.0274 | 0.0621 / 0.0297 |
| Sports | 0.0222 / 0.0107 | 0.0217 / 0.0107 | 0.0299 / 0.0180 | 0.0283 / 0.0168 |
| Toys | 0.0246 / 0.0110 | 0.0270 / 0.0118 | 0.0360 / 0.0162 | 0.0390 / 0.0172 |

## 7. Cold start (Beauty, 605 held-out items, recommenders over 3 seeds)

| Method | R@10 among held-out items only (1059 users) | R@10 among all items, same users |
|---|---|---|
| Random | 0.0189 | - |
| Plain | 0.1039 | 0.0006 |
| No graph | 0.1168 | 0.0009 |
| Graph-TIGER, full score | 0.2049 | 0.0054 |
| Graph-TIGER, item head only | 0.2213 | - |
| Content neighbours | 0.2266 | - |
| Graph neighbours (imputed vectors) | 0.2200 | - |
| Content + graph neighbours | 0.2568 | - |

Unseen items almost never reach the global top 10, and a simple neighbour rule ranks them better than the generative model.

## 8. Cost (Beauty, idle L40S, seed 2024)

|  | Plain | Graph-TIGER |
|---|---|---|
| Parameters | 13.58M | 13.90M |
| Training to early stop | 9.1 min | 6.0 min |
| Batch scoring, ms per user | 0.052 | 0.055 |
| Single request p50 / p95, ms | 3.8 / 3.9 | 6.7 / 7.1 |

Re-scoring only the top 50 items of the item head (`--cands 50`) keeps 100.1 to 103.3% of full R@10 across the four datasets.

## 9. Agreement with official RPG (Sentence-T5 text)

| Dataset | Seeds | Official RPG, exhaustive (R@10 / N@10) | Our Plain | Exhaustive over graph decoding, R@10 |
|---|---|---|---|---|
| Beauty | 3 | 0.0718 / 0.0418 | 0.0699 / 0.0411 | +1.1 to +1.6% |
| Sports | 3 | 0.0423 / 0.0241 | 0.0415 / 0.0237 | +1.9 to +2.7% |
| Toys | 3 | 0.0793 / 0.0459 | 0.0790 / 0.0461 | +1.1 to +1.6% |

## 10. Sensitivity of Graph-TIGER (Beauty, one setting changed at a time, 3 seeds)

| Setting | R@10 / N@10 on test [validation N@10] (seeds) |
|---|---|
| final: window 3, 128-d, item-loss weight 0.3 | 0.0925 / 0.0522 [0.0642] (3) |
| window 1 | 0.0873 / 0.0522 [0.0666] (3) |
| window 2 | 0.0925 / 0.0523 [0.0648] (3) |
| window 5 | 0.0924 / 0.0511 [0.0635] (3) |
| 32-d | 0.0881 / 0.0508 [0.0656] (3) |
| 64-d | 0.0900 / 0.0519 [0.0655] (3) |
| 256-d | 0.0923 / 0.0513 [0.0630] (3) |
| item-loss weight 0.5 | 0.0920 / 0.0519 [0.0649] (3) |
| item-loss weight 1.0 | 0.0915 / 0.0521 [0.0649] (3) |
| no graph | 0.0790 / 0.0456 [0.0613] (3) |

Validation N@10 is higher for several settings other than the final one, most clearly for window 1; none of them has a significantly higher test R@10.

## Limits

- Graph-TIGER uses collaborative statistics from the training data; TIGER, RPG and ACERec use item text only.
- The item-loss weight, EMA decay, window and graph size were fixed during development on Beauty, when Beauty test scores were also looked at; validation prefers some other values (section 10).
- The placement was chosen on Beauty; on Sports and Toys validation prefers the graph inside the semantic IDs (section 5).
- Under the temporal split the graph lowers accuracy on Sports.
- Published numbers are treated as exact; they use their own seeds, decoding and in some cases a different text encoder.
- In leave-one-out the graph can use other users' interactions that are later than a test target; the temporal split removes this.
- Toys and Sports stay below the best published NDCG; EASE and its ensemble were not run on CDs.

## Run names in runs.csv

| Run | Meaning (flags of main.py) |
|---|---|
| plain | `--no-graph` |
| ours | `--dense-w 0.3 --ema 0.99` (transition graph is the default input) |
| nograph | `--no-graph --dense-w 0.3 --ema 0.99` |
| svd128 / svd64 | gated transition graph only (`--graph-emb` for the 64-d file) |
| lgcn256 / lgcn128 | gated LightGCN 64-d / 128-d only (256 refers to the batch size) |
| lgcn128_ours / _i01 / _ema | LightGCN 128-d with item loss 0.3 + EMA / 0.1 + EMA / EMA |
| abl_g_* / abl_n_* | with / without graph; `item` = item loss 0.3, `ema` = EMA, `i01` = item loss 0.1 + EMA |
| ab_lgcn_dense / ab_lgcn_ema | LightGCN 64-d with item loss / EMA, seed 2024 |
| ab_tok05 / ab_tok10 | Graph-TIGER plus graph inside the IDs (`--token-graph 0.5 / 1.0`) |
| pl_rerank_* | `--rerank-graph` with `--gammas` |
| pl_codes_* | `--no-graph --token-graph` weight 0.5 / 1.0 |
| t_* | temporal split (`--temporal 0.8,0.9`); `t_ft` fine-tuned, `t_retrain` retrained |
| c_* | cold-start split (`--holdout`) |
| full_rerank | placement A with `--dense-w 0.3 --ema 0.99` |
| full_codes_* / full_both_* | graph inside the IDs without / with the gated input, plus item loss and EMA |
| sens_w* / sens_d* / sens_dw* | graph window / graph size / item-loss weight changed |
