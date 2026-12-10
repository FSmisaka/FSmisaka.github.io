---
title: "[2026] GainReason"
paper_title: "Learning to Reason with Predictive Gains for Generative Recommendation"
year: 2026
domain: "Recommendation Systems"
model: "GainReason"
venue: "arXiv"
---

# 对 Rec Rationale 做句子级信用分配

## 论文

### Thinking 并不是总优于 Non-Thinking
    
- **OneReason Technical Report（2026.06）**：指出生成式推荐需要同时解决对用户历史的感知和高质量的兴趣推断问题，单纯激活语言推理能力并不足够。

- Why Thinking Hurts（EMNLP 2026）：发现 Linguistic Inertia（语言惯性）现象。模型生成自然语言 CoT 后，可能过度依赖文本上下文，降低对历史 SID 信息的利用。

- The Disconnect Between Better Descriptive Reasoning Trace Quality and Recommendation Effectiveness（2026.08）：指出自然语言推理质量与实际推荐效果之间存在脱节。

具体 2 个失败模式：

1. Intra-Reasoning 信用分配问题：一条 CoT 中不同句子可能有不同贡献，但 GRPO 给所有句子同样的奖励。

2. Intra-Group 问题：GRPO 组内 zero-advantage group ratio 在 50% 甚至更高。

### 之前的解决方案

1. Outcome-level Reward

    - SIDReasoner: StepRule

    - OneRec-Think: Rollout-beam

    - Evo-Rec: NDCG

2. Process-level Reward

    - SAPO: 逐个生成 SID 并在生成 SID 后直接分配该级 SID 的奖励

3. 评价 CoT 的质量，但事实上自然语言推理质量与实际推荐效果之间存在脱节。

### GainReason 的方案

其实在 OneReason 中已经出现过了，只是 GainReason 把它转化为了句子级 RL Reward。

首先定义 $\ell_j$：代表推理了 $j$ 句话以后，在 teacher forcing 模式下模型输出正确 SID 的联合概率。

$$
\ell_j=
\frac{1}{L}
\sum_{l=1}^{L}
\log\pi_\theta
(y_l^*\mid H,O_{\le j},y_{<l}^*)
$$

其中 $L$ 是码本层数，$O$ 是 rollout，$y^*_l$是正确 SID 的第 L 个。

每个句子的 PG (Predictive Gain) 为

$$
r_j^{\mathrm{PG}}
=\ell_j-\ell_{j-1}
$$

对应的 Advantage 是 Groupwise Normalization

$$
A_{i,j} = \frac{r_{i,j}^{\mathrm{PG}} - \mu}{\sigma}
$$

## Loss

### PGRO

定义 Importance Sampling Ratio

$$
\rho_{i,t}(\theta)
=
\frac{
\pi_\theta(o_{i,t}\mid H,o_{i,<t})
}{
\pi_{\theta_{\mathrm{old}}}
(o_{i,t}\mid H,o_{i,<t})
}
$$

GainReason 使用 PPO/GRPO 风格的 Clipped Objective：
$$
\mathrm{CLIP}_{\epsilon}(\rho,A)
=
\min\left(
\rho A,\,
\mathrm{clip}(\rho,1-\epsilon,1+\epsilon)A
\right)
$$

最终，PGRO 的 Loss 为论文 Eq. 11：
$$
\mathcal L_{\mathrm{PGRO}}(\theta)
=
-\mathbb E
\left[
\frac{1}{G}
\sum_{i=1}^{G}
\frac{1}{|O_i|}
\sum_{t=1}^{|O_i|}
\mathrm{CLIP}_{\epsilon}
(\rho_{i,t},A_{i,t})
\right]
$$

### PGRU

对于 $\left| R_i^{\mathrm{PG}} \right| < 0.1$ 的半对半错 CoT 做加权 SFT。

$$
R_i^{\mathrm{PG}}
=
\ell_{i,N_i}-\ell_{i,0}
$$

$$
\mathcal L_{\mathrm{PGRU}}(\theta)
=
-\mathbb E
\left[
\frac{1}{G}
\sum_{i=1}^{G}
\mathrm{sg}(w_i)
\log\pi_\theta(y^*\mid H,O_i)
\right]
$$