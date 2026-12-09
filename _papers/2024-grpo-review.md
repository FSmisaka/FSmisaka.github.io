---
title: "[2024] grpo"
paper_title: "DeepSeekMath: Pushing the Limits of Mathematical Reasoning in Open Language Models"
year: 2024
domain: "LLMs"
model: "GRPO"
venue: "arXiv"
---

# GRPO

## 前向

1. 第一次前向（no grad）$\pi_{old}$: 

    256 queries * 16 rollout = 4096 条  
    算每条样本每个 token 的 log prob：

    $$ 
    p_{\mathrm{old},i,t} = \pi_{\theta_{\mathrm{old}}}(o_{i,t}\mid q,o_{i,<t}) 
    $$

2. 打分，在组内做标准化，每个样本的分为 $\hat{A}_i$

3. 第二次前向（带计算图）$\pi_{\theta}$: 

    算每条样本每个 token 的 log prob：

    $$ 
    p_{\theta,i,t} = \pi_\theta(o_{i,t}\mid q,o_{i,<t}) 
    $$

    ⬆️ 是模型参数的函数，用于后续梯度下降 & 模型参数更新

## Loss

$$
\begin{aligned} \mathcal L_{\mathrm{GRPO}}(\theta) =
&-\frac{1}{G}\sum_{i=1}^{G} \frac{1}{|o_i|} \sum_{t=1}^{|o_i|} \Bigg[ \\ 
&\quad\min\left( \rho_{i,t}\hat A_i,\, \operatorname{clip}(\rho_{i,t},1-\epsilon,1+\epsilon) \hat A_i \right) \\ 
&\quad-\beta D_{\mathrm{KL}} \left(\pi_\theta\Vert\pi_{\mathrm{ref}}\right) \Bigg] 
\end{aligned} 
$$