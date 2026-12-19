# A281648 の 2 の冪における値 — Lean 4 形式化

[証明ノート](../281648_power_of_two_proof.md)の次の二つの結論を、Lean 4 と Mathlib で形式化します。

```math
a(2^k)=2^k-1\quad\Longleftrightarrow\quad k\le32\qquad(k\ge0).
```

```math
a(2^{33})=2^{32}-1\ne2^{33}-1.
```

## 定義と証明範囲

`a281648 n` は Mathlib のベルヌーイ数 `bernoulli (2 * n)` の既約分子に対する整数剰余です。分母は正で、符号規約は $`B_1=-1/2`$ です。定義域は自然数とし、主定理には正の入力である $`2^k`$ のみが現れます。自然数の指数 $`k`$ は、元の主張の非負整数の指数に対応します。

```lean
noncomputable def a281648 (n : ℕ) : ℤ :=
  (bernoulli (2 * n)).num % (n : ℤ)

theorem a281648_pow_two_iff (k : ℕ) :
    a281648 (2 ^ k) = (2 : ℤ) ^ k - 1 ↔ k ≤ 32

theorem a281648_two_pow_thirty_three :
    a281648 (2 ^ 33) = (2 : ℤ) ^ 32 - 1
```

次の順に元のベルヌーイ数の定義から結論へ接続します。

1. Mathlib の `Bernoulli.vonStaudt_clausen` から、既約分母を該当する素数の積として求めます。
2. 添字が 2 の冪のとき、分母の奇数部分が該当するフェルマー素数の積 `oddDenom k` に等しいことを証明します。
3. Mathlib の `sum_range_pow 2 m` を使い、$`0^m+1^m=1`$ から証明ノートの合同式を導きます。`Finset.range 2` に含まれるのは $`0`$ と $`1`$ です。
4. 有理数の合同式から、既約分子と `oddDenom k` の整数剰余が等しいことを証明します。
5. 最初の五つのフェルマー数の素数性、六番目の合成数性、および後続因子の合同式から、指数の分類と 33 での値を導きます。

合同式は、分母が奇数の有理数の部分環 `twoIntegrals` を用いて次のように表します。

```lean
theorem bernoulli_power_congruence {s : ℕ} (hs : 2 ≤ s) :
    (2 * bernoulli (2 ^ s) - 1) / (2 : ℚ) ^ (s + 1) ∈ twoIntegrals
```

分母の定理には Mathlib の証明を用い、上の合同式を含む各接続補題も証明します。3330 の値と、10000 以下の解の列挙は、このプロジェクトの検証範囲に含めません。

## ファイル構成

- `A281648Lean/Definitions.lean` — 元の数列、フェルマー因子、積の定義
- `A281648Lean/BernoulliDenominator.lean` — 分母の定理から既約分母の積表示を導出
- `A281648Lean/FermatDenominator.lean` — 2 の冪での分母とフェルマー数の対応
- `A281648Lean/TwoAdic.lean` — 分母が奇数の有理数と、べき和に必要な整除性
- `A281648Lean/PowerCongruence.lean` — べき和からベルヌーイ数の合同式を導出
- `A281648Lean/FermatProducts.lean` — フェルマー数の積の剰余と指数の分類
- `A281648Lean/NumeratorBridge.lean` — 有理数の合同式から既約分子の整数剰余への接続
- `A281648Lean/PowerOfTwo.lean` — 元の数列についての主定理
- `A281648Lean/Main.lean` — 公開定理の入口
- `A281648Lean/AxiomAudit.lean` — 主定理と主要な接続補題の公理監査

## 検証方法

Lean は `lean-toolchain` で 4.30.0 に、Mathlib は `lake-manifest.json` で 4.30.0 のコミット `c5ea00351c28e24afc9f0f84379aa41082b1188f` に固定しています。間接依存も固定しているため、通常の検証に `lake update` は不要です。

`281/281648` から `cd A281648Lean` で `lakefile.toml` のあるディレクトリに移動します。Lean の管理には elan、初回の依存取得には Git とネットワーク接続が必要です。

### 初回

次の3モジュールとその依存先のキャッシュを取得し、証明のビルドと主要9定理の公理検査を行います。

```sh
lake exe cache get \
  Mathlib.NumberTheory.Bernoulli \
  Mathlib.NumberTheory.Fermat \
  Mathlib.Tactic.NormNum.Prime &&
lake build +A281648Lean.AxiomAudit
```

### 2回目以降

依存関係とキャッシュが揃っていれば、次のコマンドだけで検証できます。変更がない場合、Lake は前回の検査結果を再表示します。

```sh
lake build +A281648Lean.AxiomAudit
```

## 移動・配布

`A281648Lean` ディレクトリには、ソース、README、`.gitignore`、`lean-toolchain`、`lakefile.toml`、`lake-manifest.json` を含めてください。ビルド設定とソースは親リポジトリや特定の配置先に依存しません。証明ノートへのリンクも利用する場合は、親の `281648` ディレクトリ全体を移動してください。

`.lake/` は依存パッケージと生成物のキャッシュなので、配布には不要です。移動先にキャッシュがなければ、初回の手順を実行してください。

## 検証記録

2026年11月30日の全体ビルドと個別の公理検査では、エラー・警告ともに0件でした。主要9定理が依存する公理は、いずれも Lean の標準公理 `propext`、`Classical.choice`、`Quot.sound` のみです。

証明ソースに `sorry`、`admit`、`sorryAx`、独自の `axiom` 宣言がないことも確認しました。Markdown は共通チェッカーによる GitHub 互換のソース構文検査を行っています。
