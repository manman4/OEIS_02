import A281648Lean.Definitions
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Positivity

open Finset Nat

namespace A281648Lean

theorem first_fermat_primes :
    Nat.Prime (fermatNumber 0) ∧ Nat.Prime (fermatNumber 1) ∧
    Nat.Prime (fermatNumber 2) ∧ Nat.Prime (fermatNumber 3) ∧
    Nat.Prime (fermatNumber 4) := by
  norm_num [fermatNumber]

theorem fermat_five_composite : ¬ Nat.Prime (fermatNumber 5) := by
  norm_num [fermatNumber]

theorem fermatFactor_five (k : ℕ) : fermatFactor k 5 = 1 := by
  simp [fermatFactor, fermat_five_composite]

theorem fermatFactor_eq_one {k j : ℕ} (h : k + 1 < 2 ^ j) :
    fermatFactor k j = 1 := by
  simp [fermatFactor, not_le.mpr h]

theorem oddDenom_pos (k : ℕ) : 0 < oddDenom k := by
  apply Finset.prod_pos
  intro j _
  unfold fermatFactor
  split_ifs
  · exact lt_trans (by decide : 0 < 2) (two_lt_fermatNumber j)
  · decide

theorem odd_oddDenom (k : ℕ) : Odd (oddDenom k) := by
  have h (n : ℕ) : Odd (∏ j ∈ range n, fermatFactor k j) := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [prod_range_succ]
      apply ih.mul
      unfold fermatFactor
      split_ifs
      · exact odd_fermatNumber n
      · decide
  exact h (k + 2)

theorem oddDenom_small {k : ℕ} (hk : k ≤ 33) :
    oddDenom k = if k = 0 then 3 else
      if k ≤ 2 then 15 else if k ≤ 6 then 255 else
        if k ≤ 14 then 65535 else 4294967295 := by
  have ht (j : ℕ) (hj : 6 ≤ j) : fermatFactor k j = 1 := by
    apply fermatFactor_eq_one
    have hp : (64 : ℕ) ≤ 2 ^ j := by
      simpa using (Nat.pow_le_pow_right (by decide : 0 < 2) hj)
    omega
  have hp := first_fermat_primes
  by_cases h : k < 4
  · interval_cases k <;>
      norm_num [oddDenom, fermatFactor, fermatNumber, Finset.prod_range_succ]
  · have he : oddDenom k = ∏ j ∈ range 6, fermatFactor k j := by
      symm
      apply Finset.prod_subset (Finset.range_mono (by omega : 6 ≤ k + 2))
      intro j _ hj
      exact ht j (by simpa using hj)
    rw [he]
    have h4 : (4 : ℕ) ≤ k := by omega
    have h6 : ¬ (64 : ℕ) ≤ k + 1 := by omega
    norm_num [Finset.prod_range_succ, fermatFactor, fermatNumber]
    split_ifs <;> omega

theorem fermat_high_mod {j : ℕ} (hj : 6 ≤ j) :
    Nat.ModEq (2 ^ 33) (fermatNumber j) 1 := by
  have h : 33 ≤ 2 ^ j := by
    have := Nat.pow_le_pow_right (by decide : 0 < 2) hj
    norm_num at this
    omega
  have hd : 2 ^ 33 ∣ 2 ^ (2 ^ j) := pow_dvd_pow 2 h
  simpa [fermatNumber] using
    (Nat.modEq_zero_iff_dvd.mpr hd).add (Nat.ModEq.refl 1)

theorem oddDenom_large_mod {k : ℕ} (hk : 33 ≤ k) :
    Nat.ModEq (2 ^ 33) (oddDenom k) (2 ^ 32 - 1) := by
  have he : k + 2 = 6 + (k - 4) := by omega
  unfold oddDenom
  rw [he, Finset.prod_range_add]
  have hfirst : (∏ j ∈ range 6, fermatFactor k j) = 2 ^ 32 - 1 := by
    have hp := first_fermat_primes
    norm_num [Finset.prod_range_succ, fermatFactor, fermatNumber]
    split_ifs <;> omega
  rw [hfirst]
  have htail (n : ℕ) :
      Nat.ModEq (2 ^ 33) (∏ j ∈ range n, fermatFactor k (6 + j)) 1 := by
    induction n with
    | zero => simpa using (Nat.ModEq.refl (n := 2 ^ 33) 1)
    | succ n ih =>
      rw [Finset.prod_range_succ]
      have hf : Nat.ModEq (2 ^ 33) (fermatFactor k (6 + n)) 1 := by
        unfold fermatFactor
        split_ifs
        · exact fermat_high_mod (by omega)
        · rfl
      simpa using ih.mul hf
  simpa using (Nat.ModEq.refl (2 ^ 32 - 1)).mul (htail (k - 4))

theorem oddDenom_pred_iff (k : ℕ) :
    oddDenom k % 2 ^ k = 2 ^ k - 1 ↔ k ≤ 32 := by
  by_cases hk : k ≤ 32
  · have hs := oddDenom_small (by omega : k ≤ 33)
    rw [hs]
    interval_cases k <;> norm_num
  · have hk33 : 33 ≤ k := by omega
    have hm := oddDenom_large_mod hk33
    constructor
    · intro h
      have hd : 2 ^ 33 ∣ 2 ^ k := pow_dvd_pow 2 hk33
      have hp : (0 : ℕ) < 2 ^ k := by positivity
      have he : (2 ^ k - 1) % 2 ^ 33 = 2 ^ 33 - 1 := by
        omega
      have : oddDenom k % 2 ^ 33 = 2 ^ 33 - 1 := by
        rw [← Nat.mod_mod_of_dvd (oddDenom k) hd, h, he]
      change oddDenom k % 2 ^ 33 = (2 ^ 32 - 1) % 2 ^ 33 at hm
      norm_num at hm this
      omega
    · omega

theorem oddDenom_thirty_three : oddDenom 33 = 2 ^ 32 - 1 := by
  simpa using oddDenom_small (k := 33) (by decide)

end A281648Lean
