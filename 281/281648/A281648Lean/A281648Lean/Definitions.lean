import Mathlib.NumberTheory.Bernoulli
import Mathlib.NumberTheory.Fermat

/-! # The Bernoulli numerator sequence and Fermat factors -/

namespace A281648Lean

open Nat

/-- Nonnegative remainder of the reduced numerator of `B_(2n)` modulo `n`.
At `n = 0` this uses Lean's total integer remainder convention. -/
noncomputable def a281648 (n : ℕ) : ℤ :=
  (bernoulli (2 * n)).num % (n : ℤ)

/-- The contribution of a possible Fermat prime to the odd denominator. -/
def fermatFactor (k j : ℕ) : ℕ :=
  if 2 ^ j ≤ k + 1 ∧ Nat.Prime (fermatNumber j) then fermatNumber j else 1

/-- Candidate odd part of the denominator of `B_(2^(k+1))`. -/
def oddDenom (k : ℕ) : ℕ :=
  ∏ j ∈ Finset.range (k + 2), fermatFactor k j

end A281648Lean
