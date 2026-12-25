import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.NumberTheory.Divisors

/-! Normalized Eisenstein series and the reduced denominators in A288989. -/

namespace A288989

open PowerSeries

def sigma (k m : ℕ) : ℤ := ∑ d ∈ m.divisors, (d : ℤ) ^ k

def c (m : ℕ) : ℤ := 65520 * sigma 11 m

def b (m : ℕ) : ℤ := if m = 0 then 1 else -24 * sigma 13 m

noncomputable section

def E12 : PowerSeries ℚ := mk fun m => if m = 0 then 1 else (c m : ℚ) / 691

def E14 : PowerSeries ℚ := mk fun m => (b m : ℚ)

/-- The quotient E₁₄/E₁₂ in the formal power series ring. -/
def quotient : PowerSeries ℚ := E14 * E12⁻¹

def r (n : ℕ) : ℚ := coeff n quotient

def a (n : ℕ) : ℕ := (r n).den

@[simp] theorem c_one : c 1 = 65520 := by
  simp [c, sigma]

@[simp] theorem b_zero : b 0 = 1 := by simp [b]

@[simp] theorem constantCoeff_E12 : constantCoeff E12 = 1 := by
  simp [E12]

/-- The constant term of E₁₂ ensures existence and uniqueness of the quotient. -/
theorem quotient_iff (f : PowerSeries ℚ) : f = quotient ↔ E12 * f = E14 := by
  rw [mul_comm E12 f]
  exact PowerSeries.eq_mul_inv_iff_mul_eq (φ₃ := E12) (by simp)

theorem mul_quotient : E12 * quotient = E14 :=
  (quotient_iff quotient).mp rfl

end

end A288989
