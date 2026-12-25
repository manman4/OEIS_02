import A288989Lean.Definitions
import Mathlib.Algebra.BigOperators.NatAntidiagonal
import Mathlib.Tactic.Ring

/-! Coefficient comparison and the integer recurrence for the scaled coefficients. -/

namespace A288989

open PowerSeries Finset

/-- Equation (1), with the positive index written as j + 1. -/
theorem recurrence (n : ℕ) :
    r n = (b n : ℚ) - ∑ j ∈ range n, (c (j + 1) : ℚ) / 691 * r (n - (j + 1)) := by
  have h := congrArg (coeff n) mul_quotient
  rw [coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk, sum_range_succ'] at h
  simp only [E12, E14, coeff_mk, Nat.succ_ne_zero, if_false, if_true, one_mul,
    Nat.sub_zero] at h
  exact eq_sub_of_add_eq (by rw [add_comm]; exact h)

@[simp] theorem r_zero : r 0 = 1 := by
  rw [recurrence]
  simp

/-- The integral recurrence (2). The index j + 1 runs from 1 to n. -/
def scaled (n : ℕ) : ℤ :=
  691 ^ n * b n - ∑ j : Fin n, c (j.val + 1) * 691 ^ j.val * scaled (n - (j.val + 1))
termination_by n
decreasing_by omega

theorem scaled_recurrence (n : ℕ) :
    scaled n = 691 ^ n * b n - ∑ j ∈ range n, c (j + 1) * 691 ^ j * scaled (n - (j + 1)) := by
  rw [scaled, ← Fin.sum_univ_eq_sum_range]

@[simp] theorem scaled_zero : scaled 0 = 1 := by
  rw [scaled_recurrence]
  simp

/-- The recurrence clears all denominators of the power series coefficient. -/
theorem scaled_eq (n : ℕ) : (scaled n : ℚ) = 691 ^ n * r n := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    rw [scaled_recurrence, recurrence n, mul_sub, mul_sum]
    push_cast
    congr 1
    apply sum_congr rfl
    intro j hj
    have hjn := mem_range.mp hj
    rw [ih _ (by omega)]
    have hp : (691 : ℚ) ^ n = 691 ^ j * 691 * 691 ^ (n - (j + 1)) := by
      rw [← pow_succ, ← pow_add, Nat.add_sub_of_le hjn]
    rw [hp]
    ring

theorem r_eq_div (n : ℕ) : r n = (scaled n : ℚ) / ↑((691 : ℤ) ^ n) := by
  rw [eq_div_iff (by positivity), scaled_eq, mul_comm]
  push_cast
  rfl

end A288989
