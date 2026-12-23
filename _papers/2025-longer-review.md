---
title: "[2025] LONGER"
paper_title: "LONGER: Scaling Up Long Sequence Modeling in Industrial Recommenders"
year: 2025
domain: "Recommendation Systems"
model: "LONGER"
venue: "RecSys"
---

# 改变序列矩阵的维度

## Token Merge

把 $L \times d$ 的序列改为 $\frac{L}{K} \times Kd$ 的序列

减少 Transformer 的计算量