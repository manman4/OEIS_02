# A288989 の既約分母の証明

[A288989](https://oeis.org/A288989) は、正規化された Eisenstein 級数の商 $`E_{14}(q)/E_{12}(q)`$ の各係数を既約分数にしたときの正の分母を並べた数列である。
主定理 `A288989.denominator` は、すべての自然数 $`n`$ について次の等式を示す。

```math
a(n) = 691^n.
```

## 定義と証明

[証明メモ](../288989_denominator_proof.md) と同じく、$`\sigma_k(m)=\sum_{d\mid m}d^k`$ とし、次の展開で二つの形式的べき級数を定義する。

```math
E_{12}(q) = 1 + \frac{65520}{691}\sum_{m\ge 1}\sigma_{11}(m)q^m.
```

```math
E_{14}(q) = 1 - 24\sum_{m\ge 1}\sigma_{13}(m)q^m.
```

- [Definitions.lean](A288989Lean/Definitions.lean) で、商の $`q^n`$ の係数を `r n`、その既約分母を `a n` と定める。`quotient_iff` は定数項が 1 の $`E_{12}`$ による除算を特徴づける。
- [Recurrence.lean](A288989Lean/Recurrence.lean) で、積の係数を比較して式 (1) を導き、式 (2) で整数列 `scaled` を定義する。`scaled_eq` は強い帰納法により $`\mathrm{scaled}(n)=691^n r(n)`$ を示す。
- [Main.lean](A288989Lean/Main.lean) で、式 (3) と (4) から $`\mathrm{scaled}(n)\equiv 125^n\pmod{691}`$ を得る。125 と 691 は互いに素なので、$`\mathrm{scaled}(n)`$ と $`691^n`$ も互いに素である。これを有理数の既約分母の定理に適用する。$`n=0`$ では分母は 1 になる。

## 検証

Lean と Mathlib はともに v4.27.0 を使用する。このディレクトリで次のコマンドを実行する。

```sh
lake build
lake env lean A288989Lean/AxiomAudit.lean
```

[AxiomAudit.lean](A288989Lean/AxiomAudit.lean) は、主定理と途中の補題が依存する公理を `#print axioms` で表示する。
