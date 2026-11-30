import A281648Lean.TwoAdic
import Mathlib.Tactic.LinearCombination

open Finset

namespace A281648Lean

noncomputable def powerTerm (m j : ℕ) : ℚ :=
  bernoulli j * (m.choose j : ℚ) * 2 ^ (m + 1 - j) / ((m + 1 - j : ℕ) : ℚ)

theorem faulhaber_two {m : ℕ} (hm : 0 < m) :
    1 = 2 * bernoulli m + ∑ j ∈ range m, powerTerm m j := by
  have h := sum_range_pow 2 m
  norm_num only [Nat.cast_ofNat] at h
  have he : (∑ j ∈ range (m + 1),
      bernoulli j * ((m + 1).choose j : ℚ) * (2 : ℚ) ^ (m + 1 - j) / (m + 1)) =
      ∑ j ∈ range (m + 1), powerTerm m j := by
    apply sum_congr rfl
    intro j hj
    have hjm : j ≤ m := by simpa using hj
    have hd : (m + 1 - j : ℕ) ≠ 0 := by omega
    have hc : (m.choose j : ℚ) * (m + 1) =
        ((m + 1).choose j : ℚ) * (m + 1 - j : ℕ) := by
      exact_mod_cast Nat.choose_mul_succ_eq m j
    unfold powerTerm
    field_simp
    linear_combination -bernoulli j * hc
  have hl : (∑ j ∈ range 2, (j : ℚ) ^ m) = 1 := by
    simp [sum_range_succ, hm.ne']
  rw [hl] at h
  rw [he, sum_range_succ] at h
  simpa [powerTerm, add_comm, mul_comm] using h

theorem two_pow_ge_add_two {s : ℕ} (hs : 2 ≤ s) : s + 2 ≤ 2 ^ s := by
  induction hs with
  | refl => decide
  | @step s hs ih =>
    rw [pow_succ]
    omega

theorem normalized_even_term {s j : ℕ} (hs : 2 ≤ s)
    (hjm : j < 2 ^ s) (hje : Even j) :
    powerTerm (2 ^ s) j / (2 : ℚ) ^ (s + 1) ∈ twoIntegrals := by
  let m := 2 ^ s
  let h := m - j
  have hm : 0 < m := by dsimp [m]; positivity
  have hh : 0 < h := by dsimp [h, m]; omega
  have hme : Even m := by
    dsimp [m]
    exact even_two.pow_of_ne_zero (by omega)
  have hhe : Even h := by
    dsimp [h]
    rw [Nat.even_iff] at hme hje ⊢
    omega
  have hden : Odd (h + 1) := hhe.add_one
  obtain ⟨r, hr⟩ := hje
  have hb : 2 * bernoulli j ∈ twoIntegrals := by
    rw [hr, ← two_mul]
    exact two_mul_bernoulli_mem r
  have hc : (m.choose j : ℚ) * h = (m : ℚ) * ((m - 1).choose j : ℚ) := by
    have hc := Nat.choose_mul_succ_eq (m - 1) j
    rw [Nat.sub_add_cancel hm] at hc
    dsimp [h]
    exact_mod_cast (by simpa [mul_comm] using hc.symm :
      m.choose j * (m - j) = m * (m - 1).choose j)
  have hscl : (2 : ℚ) ^ (s + 1) = 2 * (m : ℚ) := by
    dsimp [m]
    rw [Nat.cast_pow, pow_succ]
    ring
  have hexp : (2 : ℚ) ^ (m + 1 - j) = (2 : ℚ) ^ (h - 1) * 2 * 2 := by
    rw [← pow_succ, ← pow_succ]
    congr 1
    dsimp [h]
    omega
  have hdeneq : m + 1 - j = h + 1 := by dsimp [h]; omega
  have he : powerTerm m j / (2 : ℚ) ^ (s + 1) =
      ((m - 1).choose j : ℚ) * ((2 : ℚ) ^ (h - 1) / h) *
        (2 * bernoulli j) * ((h + 1 : ℕ) : ℚ)⁻¹ := by
    unfold powerTerm
    rw [hexp, hdeneq, hscl]
    push_cast
    field_simp
    linear_combination (bernoulli j) * hc
  change powerTerm m j / (2 : ℚ) ^ (s + 1) ∈ twoIntegrals
  rw [he]
  exact twoIntegrals.mul_mem
    (twoIntegrals.mul_mem
      (twoIntegrals.mul_mem (natCast_mem twoIntegrals _) (power_div_mem hh)) hb)
    (inv_odd_mem hden)

theorem pow_ratio_mem {a b : ℕ} (h : b ≤ a) :
    (2 : ℚ) ^ a / 2 ^ b ∈ twoIntegrals := by
  have he : (2 : ℚ) ^ a / 2 ^ b = 2 ^ (a - b) := by
    apply (div_eq_iff (by positivity)).mpr
    rw [← pow_add, Nat.sub_add_cancel h]
  rw [he]
  exact twoIntegrals.pow_mem (natCast_mem twoIntegrals 2) _

theorem normalized_term_mem {s j : ℕ} (hs : 2 ≤ s) (hj : j < 2 ^ s) :
    powerTerm (2 ^ s) j / (2 : ℚ) ^ (s + 1) ∈ twoIntegrals := by
  have hm : 0 < 2 ^ s := by positivity
  have hmge := two_pow_ge_add_two hs
  have hme : Even (2 ^ s) := even_two.pow_of_ne_zero (by omega)
  by_cases hj0 : j = 0
  · subst j
    have he : powerTerm (2 ^ s) 0 / (2 : ℚ) ^ (s + 1) =
        ((2 : ℚ) ^ (2 ^ s + 1) / 2 ^ (s + 1)) * ((2 ^ s + 1 : ℕ) : ℚ)⁻¹ := by
      simp only [powerTerm, bernoulli_zero, Nat.choose_zero_right,
        Nat.sub_zero, Nat.cast_one, mul_one, one_mul, div_eq_mul_inv]
      ring
    rw [he]
    exact twoIntegrals.mul_mem (pow_ratio_mem (by omega)) (inv_odd_mem hme.add_one)
  by_cases hj1 : j = 1
  · subst j
    have hpow : (2 : ℚ) ^ (2 ^ s) = (2 : ℚ) ^ (2 ^ s - 1) * 2 := by
      rw [← pow_succ, Nat.sub_add_cancel hm]
    have he : powerTerm (2 ^ s) 1 / (2 : ℚ) ^ (s + 1) =
        -((2 : ℚ) ^ (2 ^ s - 1) / 2 ^ (s + 1)) := by
      unfold powerTerm
      simp only [bernoulli_one, Nat.choose_one_right, Nat.add_sub_cancel_right]
      rw [hpow]
      field_simp
    rw [he]
    exact twoIntegrals.neg_mem (pow_ratio_mem (by omega))
  rcases Nat.even_or_odd j with hje | hjo
  · exact normalized_even_term hs hj hje
  · simp [powerTerm, bernoulli_eq_zero_of_odd hjo (by omega)]

/-- The congruence in the note: `2 B_(2^s) - 1` is divisible by `2^(s+1)`
in the ring of rationals with odd denominator. -/
theorem bernoulli_power_congruence {s : ℕ} (hs : 2 ≤ s) :
    (2 * bernoulli (2 ^ s) - 1) / (2 : ℚ) ^ (s + 1) ∈ twoIntegrals := by
  have hf := faulhaber_two (m := 2 ^ s) (by positivity)
  have hsum : (∑ j ∈ range (2 ^ s), powerTerm (2 ^ s) j) /
      (2 : ℚ) ^ (s + 1) ∈ twoIntegrals := by
    rw [Finset.sum_div]
    apply twoIntegrals.sum_mem
    intro j hj
    exact normalized_term_mem hs (mem_range.mp hj)
  have he : (2 * bernoulli (2 ^ s) - 1) / (2 : ℚ) ^ (s + 1) =
      -((∑ j ∈ range (2 ^ s), powerTerm (2 ^ s) j) / (2 : ℚ) ^ (s + 1)) := by
    rw [hf]
    ring
  rw [he]
  exact twoIntegrals.neg_mem hsum

end A281648Lean
