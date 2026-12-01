/-
Copyright (c) 2026 Yegor Gorodzha. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Yegor Gorodzha
-/
module

import Hadwiger.Rigidity

open Hadwiger
open scoped ENat ENNReal Pointwise

-- Exercise the dimension-one sharpness case through the main theorem.
example : fractionalIlluminationNumber (unitCube 1) = (2 : ℝ≥0∞) := by
  have hParallel : IsParallelotope (unitCube 1) :=
    ⟨AffineEquiv.refl ℝ _, Set.image_id _⟩
  exact ((fractionalIlluminationNumber_le_and_eq_iff (by decide)
    ⟨0, zero_mem_interior_unitCube 1⟩).2.mpr hParallel).trans (pow_one _)

-- Check the covering-number statement at scale one half in dimension two.
example :
    (2 : ℕ∞) ^ 2 ≤ ConvexGeom.translativeCoveringNumber
      (unitCube 2 : Set (EuclideanSpace ℝ (Fin 2)))
      ((1 / 2 : ℝ) • (unitCube 2 : Set (EuclideanSpace ℝ (Fin 2)))) := by
  exact pow_two_le_translativeCoveringNumber_unitCube 2
    (r := 1 / 2) (by norm_num : (1 / 2 : ℝ) ∈ Set.Ioo 0 1)
