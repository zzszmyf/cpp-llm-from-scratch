# L2：Tensor 与反向传播

## 目标

理解**计算图**、**链式法则**、以及为什么反向传播是前向的逆序。亲手实现一个最小的反向模式自动微分。

## 前置

L1：矩阵乘。

## 两条路，选一条

### 路线 A：tape autograd（推荐）

每个算子记录：输入节点、输出值、以及“给定输出梯度，如何算输入梯度”的规则。

```cpp
struct Node {
    Matrix value;
    Matrix grad;                 // 同 shape，累加
    std::vector<Node*> parents;
    std::function<void()> backward;   // 用本节点的 grad 更新 parents 的 grad
};
```

前向：建图。
反向：按拓扑逆序调用 `backward`。

好处：算子只写一次；后面 MLA/MoE 都能复用。

### 路线 B：逐层手写 backward

每个模块提供一个 `backward(dout) -> din`，自己保存前向的中间量。更直白，但代码量随层数线性增长。

> 建议先 A，再用 B 的心智模型去检查 A 是否写对。

## 必做算子

| 算子 | 前向 | 反向 |
|---|---|---|
| `add` | `C = A + B` | `dA += dC`, `dB += dC` |
| `mul`（逐元素） | `C = A ⊙ B` | `dA += dC ⊙ B`, `dB += dC ⊙ A` |
| `matmul` | `C = A @ B` | `dA = dC @ Bᵀ`, `dB = Aᵀ @ dC` |
| `transpose` | `C = Aᵀ` | `dA = dCᵀ` |
| `sum` | `c = Σ A` | `dA = 全 c 填充` |
| `relu` | `max(0, x)` | `dX = dY ⊙ (x > 0)` |
| `softmax`（逐行） | `p = exp(x) / Σ exp(x)` | `dX = (dY − Σ(dY ⊙ p)) ⊙ p` |
| `cross_entropy` | `−Σ y log p` | `dlogits = p − y` |

## 数值梯度校验（gradcheck）

对任意标量函数 `f` 和输入 `x`：

```cpp
double eps = 1e-4;
double numeric = (f(x + eps) - f(x - eps)) / (2 * eps);
double analytic = grad_x;
assert(fabs(numeric - analytic) < 1e-6 * std::max(1.0, fabs(numeric)));
```

**每个算子都要过。** 这是你判断“反向写对没有”的唯一可靠标准。

## 验收

- `add / mul / matmul / relu / softmax / cross_entropy` 全部通过 gradcheck（相对误差 < 1e-6）
- 一个两层 MLP 的 loss 对每个参数都能通过 gradcheck
- 你能口头解释：为什么 `matmul` 的反向是 `dC @ Bᵀ` 和 `Aᵀ @ dC`

## 思考题

1. 为什么反向要按拓扑逆序？如果顺序错了会怎样？
2. 为什么梯度要**累加**（`+=`）而不是赋值？举一个前向里一个节点被用两次的例子。
3. `softmax` 的反向为什么有一个 `− Σ(dY ⊙ p)` 项？
4. `cross_entropy + softmax` 合并后为什么变成 `p − onehot`？这个简化省了什么？
