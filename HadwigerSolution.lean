/-
Copyright (c) 2026 Yegor Gorodzha. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Yegor Gorodzha
-/
module

public import Hadwiger.Asymptotics
public import Hadwiger.Rigidity

/-!
# Proofs for comparison

Each declaration supplies a proved result from the library to the comparator,
which checks it against the statement in `HadwigerChallenge.lean`.
-/

open Filter Hadwiger
open scoped ENNReal

namespace HadwigerChallenge

public section

/-- Theorem 1. The sharp fractional illumination bound and its equality case. -/
theorem fractionalIlluminationNumber_le_and_eq_iff {d : ℕ} (hd : 0 < d)
    {K : ConvexBody (EuclideanSpace ℝ (Fin d))}
    (hK : (interior (K : Set (EuclideanSpace ℝ (Fin d)))).Nonempty) :
    fractionalIlluminationNumber K ≤ (2 : ℝ≥0∞) ^ d ∧
      (fractionalIlluminationNumber K = (2 : ℝ≥0∞) ^ d ↔ IsParallelotope K) :=
  Hadwiger.fractionalIlluminationNumber_le_and_eq_iff hd hK

/-- Theorem 2 with constant 23 in the linear remainder. -/
theorem eventually_worstCaseCoveringNumber_le :
    ∀ᶠ d : ℕ in atTop,
      (worstCaseCoveringNumber d : ℝ≥0∞) ≤
        ENNReal.ofReal ((2 : ℝ) ^ d * ((d : ℝ) * Real.log (d : ℝ) +
          d * Real.log (Real.log (d : ℝ)) + 23 * d)) :=
  Hadwiger.eventually_worstCaseCoveringNumber_le

/-- The optimal exponential rate with a polynomial prefactor. -/
theorem eventually_worstCaseCoveringNumber_rate :
    ∀ᶠ d : ℕ in atTop, (2 : ℝ≥0∞) ^ d ≤ (worstCaseCoveringNumber d : ℝ≥0∞) ∧
      (worstCaseCoveringNumber d : ℝ≥0∞) ≤ ENNReal.ofReal ((2 : ℝ) ^ d * (d : ℝ) ^ 3) :=
  Hadwiger.eventually_worstCaseCoveringNumber_rate

end

end HadwigerChallenge
