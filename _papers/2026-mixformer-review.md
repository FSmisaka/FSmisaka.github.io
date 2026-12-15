---
title: "[2026] MixFormer"
paper_title: "MixFormer: Co-Scaling Up Dense and Sequence in Industrial Recommenders"
year: 2026
domain: "Recommendation Systems"
model: "MixFormer"
venue: "KDD"
---

# 把 NS-Token 作为 Q 去 S-Token 中找 K 和 V

## RQ

主要关注模型容量和序列长度的协同 Scaling。具体来说，现有推荐系统主要还是序列建模和特征交叉 2 个模块，想要处理更长的序列长度，把计算资源分配给序列建模模块更佳，而如果想要提高计算量，把计算资源分配给特征交叉模块更佳。

MixFormer 则想做一个统一的模块，无论是序列变长还是想要提高计算量，都可以直接选择把计算资源分配给该模块。

之前几类模型的问题：

1. Stacked Architecture：先用序列建模得到一个特征，再把该特征和其它非序列特征一同扔进特征交叉模块。e.g. DIN + RankMixer。问题是序列信息聚合过早，深层特征交叉难以访问原始历史信息。

2. Parallel Architecture：序列建模和特征交叉置于同一多层架构中，但主要计算仍然存在分离。e.g. OneTrans，S-Token 其实看不到 NS-Token 的信息。

3. Unified Architecture：序列建模与特征交叉共享了不断更新的高阶表示。

## 前向

1. Embedding

    序列 Emb：每个序列元素的 Item ID、行为类型、时间戳等信息的 Embedding。

    非序列 Emb：所有非序列特征 Emb 拼接，切分，每一份做一个独立的线性投影，得到多个 Feature Heads。

2. Query Mixer：负责非序列特征之间的高阶交互

    首先做 HeadMixing，目的是重新组织信息，为后续 FFN 的跨 Head 交互创造条件。假设有 k 个 Feature Heads，HeadMixing 是把每个 Head 拆成 k 份，并把每个原始 Head 的第 k 份组合为新的第 k 个 Head。

    然后做 Per-head FFN，即每个 head 有自己独立的 SwiGLU FFN，目的是做 Head 内的非序列特征交叉。

3. Cross Attention

    用 Query Mixer 产生的、由非序列特征计算得到的 Query 去访问用户行为序列。行为序列 Emb 也做一下 SwiGLU FFN 得到 K 和 V。

    含义是，会根据非序列特征提取得到的信息，去用户历史序列中找需要重点关注的用户历史，并对这些历史加权。

4. Output Fusion

    对每个 Head 再做 Per-Head SwiGLU FFN，并且之后送回第 2 步 Query Mixer。