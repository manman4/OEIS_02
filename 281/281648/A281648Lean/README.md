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
3. Mathlib の `sum_range_pow` に上端 2 を代入し、証明ノートの合同式を導きます。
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

## 検証方法と移動

Lean は `lean-toolchain` に指定した 4.30.0、Mathlib は 4.30.0 のコミット `c5ea00351c28e24afc9f0f84379aa41082b1188f` を使用します。間接依存も `lake-manifest.json` で固定しています。

`A281648Lean` ディレクトリ全体を移動できます。ビルド設定とソースには、配置先の絶対パス、親リポジトリへの依存、外部ディレクトリへのシンボリックリンクを含めません。証明ノートへのリンクも利用する場合は、親の `281648` ディレクトリ全体を移動してください。

以下は、移動先の `A281648Lean` ディレクトリをカレントディレクトリとして実行します。Lean の管理には elan、依存の取得には Git とネットワーク接続が必要です。

```sh
lake exe cache get
lake build
lake env lean A281648Lean/AxiomAudit.lean
```

固定した manifest をそのまま使用します。通常の再現手順で `lake update` を実行する必要はありません。

移動・配布に含めるのはソース、README、`.gitignore`、`lean-toolchain`、`lakefile.toml`、`lake-manifest.json` です。`.lake/` は依存パッケージと生成物のキャッシュで、配布には不要です。キャッシュを省いた場合、最初のコマンドで固定された依存とコンパイル済みファイルを取得します。

公理監査では Lean/Mathlib の標準公理 `propext`、`Classical.choice`、`Quot.sound` と、追加の独自公理を区別します。

## 検証記録

2026年11月30日、上記の三つのコマンドを 当時の `lean` ディレクトリ（現在の `A281648Lean`）から実行しました。全体ビルドと個別の公理監査は、エラー・警告ともに 0 件でした。監査した九つの主要定理の依存公理は、いずれも `propext`、`Classical.choice`、`Quot.sound` のみです。

証明ソースに `sorry`、`admit`、`sorryAx`、独自の `axiom` 宣言がないことも確認しました。Markdown は共通チェッカーによる GitHub 互換のソース構文検査を行っています。
