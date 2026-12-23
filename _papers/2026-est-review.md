---
title: "[2026] EST"
paper_title: "EST: Towards Efficient Scaling Laws in Click-Through Rate Prediction via Unified Modeling"
year: 2026
domain: "Recommendation Systems"
model: "EST"
venue: "KDD"
---

# 把 NS-Token 作为 Q 去 S-Token 中找 K 和 V；让 S-Token 做 Sparse Attention 计算

## LCA Lightweight Cross-Attention

让 NS-Token 通过 Cross-Attention 从 S-Token 中提取信息。

## CSA Content Sparse Attention

让 S-Token 通过基于语义相似度的 Top-K Sparse Attention 实现序列内部交互，去除冗余的 Attention 计算。