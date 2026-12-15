---
title: "[2026] OneTrans"
paper_title: "OneTrans: Unified Feature Interaction and Sequence Modeling with One Transformer in Industrial Recommender"
year: 2026
domain: "Recommendation Systems"
model: "OneTrans"
venue: "WWW"
---

# 把 S-Token 和 NS-Token 合起来做 Mixed Causal Attention

## 前向

![forward](/images/papers/OneTrans/Method.png)

1. Embedding

    每个序列特征和非序列特征通过查表找到 Embedding

2. Unified Tokenization

    S-Token：序列中，每个物品的各个特征 Emb 与用户交互该物品的行为 Emb 被拼接，不同类型的用户交互行为会过不同的 MLP，最终每个序列中的元素得到 1 个高维向量

    NS-Token：有 2 种 tokenization 方式。其一是“Group-wise”：非序列特征先人工按照语义分组，每组的特征 Emb 拼接，并且过一个专属于该组的 MLP，得到多个高维向量。其二是“Auto-split”：所有非序列特征拼成 1 个 Emb 向量，再过 1 个 MLP 得到 1 个高维向量，最后把这个高维向量 split 为多个维度小一点的向量。

3. Mixed Causal Attention

    所有 S-Token 共享 1 个投影矩阵，每个 NS-Token 有独立的投影矩阵。

    投影以后，所有 Q、K、V 合并在一起，进入同一个 Causal Attention 模块。在该模块中，S-Token 在 NS-Token 之前，每个 Query 只会与该 Query 及以前的 Key 算点积（也就是说 S-Token 是看不到 NS-Token 的）。

4. Mixed FFN

    所有 S-Token 共享 1 个 FFN，每个 NS-Token 有独立的 FFN。

## 优化

1. Pyramid Stack

假设某层输入长度为 $L$，输出只保留末尾 $L'$ 个 token

$$
Q\in\mathbb R^{L'\times d},
\qquad
K,V\in\mathbb R^{L\times d}
$$

$$
X'=
\operatorname{Attention}(Q,K,V)
\in\mathbb R^{L'\times d}
4$

被删除的早期 token 在这一层仍然作为 K、V 提供信息，只是不再产生新的 Query 输出。下一层才处理已经缩短的序列。

时间复杂度由 $O(L^2d)$ 变为 $O(LL'd)$

2. Cross-request KV Caching

精排时会给同一个用户排序很多个商品，这时 S-Token 完全一致，只有 NS-Token 有变化。因此序列侧完全可以只计算 1 次，非序列那边则需要计算多次。