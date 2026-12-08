# L3：MLP 训练闭环

## 目标

把 L2 的算子拼成一个能训练的小网络，亲手写 SGD / Adam，看 loss 真的下降。这是“训练阶段”的最小闭环。

## 前置

L2：autograd + gradcheck。

## 任务

### 1. 线性层

```cpp
Y = X @ W + b        // X: [B, in], W: [in, out], b: [out]
```

反向：

```cpp
dW = Xᵀ @ dY
db = Σ_batch dY
dX = dY @ Wᵀ
```

### 2. 激活

先实现 ReLU，再实现 GELU 或 SwiGLU（L5 细化）。注意保存前向输入供反向使用。

### 3. Softmax + 交叉熵

合并实现，反向直接是 `p − onehot`，不要分开算，避免数值不稳。

### 4. 优化器

**SGD**

```cpp
W -= lr * dW
```

**Adam**（推荐，收敛稳）

```cpp
m = β1*m + (1-β1)*dW
v = β2*v + (1-β2)*dW*dW
m_hat = m / (1 - β1^t)
v_hat = v / (1 - β2^t)
W -= lr * m_hat / (sqrt(v_hat) + eps)
```

### 5. 训练循环

```cpp
for (epoch ...)
  for (batch ...) {
    forward -> loss
    zero_grad()
    backward()
    optimizer.step()
  }
```

## 验收

- 在一个**极小的数据集**上（比如 32 个样本的二分类）把 loss 压到接近 0
- 关掉梯度（手动置零 dW）后 loss 不再下降
- 用 gradcheck 验证 `dW / db / dX`
- 画出（或打印）loss 曲线

## 思考题

1. 为什么训练初期 loss 可能先升后降？和初始化、学习率的关系？
2. Adam 的偏差修正 `1 - β^t` 在解决什么问题？
3. 为什么“能过拟合一个小数据集”是网络实现正确的强证据？
4. 梯度消失/爆炸在这个小网络里会出现吗？怎么观察？
