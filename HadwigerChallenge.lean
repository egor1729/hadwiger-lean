/-
Copyright (c) 2026 Yegor Gorodzha. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Yegor Gorodzha
-/
module

public import Mathlib.Analysis.Convex.Body
public import Mathlib.Analysis.InnerProductSpace.PiL2
public import Mathlib.Tactic.TypeStar

/-!
# Statements for comparison

The two main theorems of Gorodzha, *Fractional illumination and the optimal exponential rate
in Hadwiger's covering conjecture* (arXiv:2609.23913v1), stated using Lean core and Mathlib alone.

## Background

Hadwiger's covering conjecture (Hadwiger 1957; posed independently in the homothetic form by
Gohberg and Markus 1960) asks whether every convex body `K ⊆ ℝ^d` can be covered by `2^d`
translates of a dilate `λK` with `0 < λ < 1`. The cube shows that `2^d` cannot be lowered.
Levi settled the planar case in 1955. Write `H(d)` for the worst case over convex bodies
in `ℝ^d`.

Rogers' covering theorem (1957) and the Rogers–Shephard inequality (1957) give the classical
bound `H(d) = O(4^d √d log d)` (Rogers and Zong 1997). Huang, Slomka, Tkocz, and Vritsiou
(JEMS 2022) improved this to `4^d e^{-c√d}`. Campos, van Hintum, Morris, and Tiba (IMRN 2024)
obtained `4^d e^{-cd/log d}`, and their bound in terms of the isotropic constant, together with
Klartag and Lehec's resolution of Bourgain's slicing problem (GAFA 2025), gives `(4 - ε)^d`.
All of these bounds are exponentially larger than `2^d`.

By Boltyanski (1960), covering by smaller homothets is equivalent to illumination: a unit
direction `u` illuminates a boundary point `x` if `x + t u` lies in the interior for some
`t > 0`. Naszódi (2009) introduced the fractional illumination number, the least total
weight of finitely many weighted directions such that the directions illuminating each
boundary point carry weight at least one. He proved that it is at most `binom(2d, d)` in
general and at most `2^d` for centrally symmetric bodies, and conjectured `2^d` for all
bodies (Conjecture 7). Artstein-Avidan and Slomka (Israel J. Math. 2015) characterized
equality in the symmetric case.

## The compared statements

* `fractionalIlluminationNumber_le_and_eq_iff` (Theorem 1): in every positive dimension, a
  convex body with nonempty interior has fractional illumination number at most `2^d`, with
  equality exactly for parallelotopes, the invertible affine images of the cube. This is
  Naszódi's conjecture with its equality case.
* `eventually_worstCaseCoveringNumber_le` (Theorem 2): for all sufficiently large `d`,
  `H(d) ≤ 2^d (d log d + d log log d + 23 d)`. The preprint states the remainder as `O(d)`;
  the formalization fixes the constant 23.
* `eventually_worstCaseCoveringNumber_rate`: for all sufficiently large `d`,
  `2^d ≤ H(d) ≤ 2^d d^3`, so `H(d) = 2^{d + O(log d)}`. The lower bound is the cube.

## What is not claimed

Hadwiger's conjecture itself, `H(d) ≤ 2^d` in every dimension, is not proved: Theorem 2
exceeds `2^d` by a factor of order `d log d`. The results determine the exponential rate of
`H(d)` and leave the polynomial factor open. The definitions require nonempty interior
explicitly, since Mathlib's `ConvexBody` permits empty interior. Theorem 1 is stated for
`d > 0`. The results are those of the preprint; their novelty rests on its literature
account.

## Definitions

The definitions below are verbatim copies of those in `Hadwiger.Statements`, which the
proof library uses. The comparator checks that every definition the statements depend on
agrees with the library's, so the two copies cannot drift apart. It fills the deliberate
proof holes with the checked declarations in `HadwigerSolution.lean`.
-/

open Filter Set
open scoped ENat ENNReal NNReal Pointwise

namespace Hadwiger

public section

section Covering

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The infimum of the cardinalities of covers by translates of a common proper dilate. -/
@[expose]
noncomputable def homotheticCoveringNumber (K : ConvexBody E) : ℕ∞ :=
  ⨅ (r : Ioo (0 : ℝ) 1) (C : Set E)
    (_ : (K : Set E) ⊆ C + ((r : ℝ) • (K : Set E))), C.encard

/-- A positive step along the unit direction `u` takes `x` into the interior of `K`. -/
@[expose]
def Illuminates (K : ConvexBody E) (u : Metric.sphere (0 : E) 1) (x : E) : Prop :=
  ∃ t : ℝ, 0 < t ∧ x + t • (u : E) ∈ interior (K : Set E)

/-- The illuminating directions at each boundary point carry at least one unit of weight. -/
@[expose]
def IsFractionalIllumination (K : ConvexBody E) (S : Finset (Metric.sphere (0 : E) 1))
    (w : Metric.sphere (0 : E) 1 → ℝ≥0) : Prop := by
  classical
  exact ∀ x ∈ frontier (K : Set E),
    1 ≤ ∑ u ∈ S.filter (fun u => Illuminates K u x), w u

/-- The infimum of the weights of finite fractional illuminations. -/
@[expose]
noncomputable def fractionalIlluminationNumber (K : ConvexBody E) : ℝ≥0∞ :=
  sInf {m | ∃ S w, IsFractionalIllumination K S w ∧ m = (∑ u ∈ S, (w u : ℝ≥0∞))}

end Covering

/-- The identification of Euclidean space with coordinate space. -/
@[expose]
noncomputable def coordinates (d : ℕ) :
    EuclideanSpace ℝ (Fin d) ≃L[ℝ] (Fin d → ℝ) :=
  PiLp.continuousLinearEquiv 2 ℝ (fun _ => ℝ)

/-- The closed coordinate cube of radius one. -/
@[expose]
noncomputable def unitCube (d : ℕ) : ConvexBody (EuclideanSpace ℝ (Fin d)) where
  carrier := (coordinates d).symm '' Icc (-1) 1
  convex' := (convex_Icc _ _).linear_image (coordinates d).symm.toLinearMap
  isCompact' := isCompact_Icc.image (coordinates d).symm.continuous
  nonempty' := ⟨0, 0, by constructor <;> intro i <;> norm_num, map_zero _⟩

/-- An invertible affine image of the coordinate cube. -/
@[expose]
def IsParallelotope {d : ℕ} (K : ConvexBody (EuclideanSpace ℝ (Fin d))) : Prop :=
  ∃ f : EuclideanSpace ℝ (Fin d) ≃ᵃ[ℝ] EuclideanSpace ℝ (Fin d),
    f '' (unitCube d : Set (EuclideanSpace ℝ (Fin d))) = (K : Set (EuclideanSpace ℝ (Fin d)))

/-- The supremum over full-dimensional convex bodies in the indicated dimension. -/
@[expose]
noncomputable def worstCaseCoveringNumber (d : ℕ) : ℕ∞ :=
  ⨆ K : {K : ConvexBody (EuclideanSpace ℝ (Fin d)) //
    (interior (K : Set (EuclideanSpace ℝ (Fin d)))).Nonempty},
    homotheticCoveringNumber K.1

end

end Hadwiger

open Hadwiger

namespace HadwigerChallenge

public section

/-- Theorem 1. The sharp fractional illumination bound and its equality case. -/
theorem fractionalIlluminationNumber_le_and_eq_iff {d : ℕ} (hd : 0 < d)
    {K : ConvexBody (EuclideanSpace ℝ (Fin d))}
    (hK : (interior (K : Set (EuclideanSpace ℝ (Fin d)))).Nonempty) :
    fractionalIlluminationNumber K ≤ (2 : ℝ≥0∞) ^ d ∧
      (fractionalIlluminationNumber K = (2 : ℝ≥0∞) ^ d ↔ IsParallelotope K) :=
  by sorry

/-- Theorem 2 with constant 23 in the linear remainder. -/
theorem eventually_worstCaseCoveringNumber_le :
    ∀ᶠ d : ℕ in atTop,
      (worstCaseCoveringNumber d : ℝ≥0∞) ≤
        ENNReal.ofReal ((2 : ℝ) ^ d * ((d : ℝ) * Real.log (d : ℝ) +
          d * Real.log (Real.log (d : ℝ)) + 23 * d)) :=
  by sorry

/-- The optimal exponential rate with a polynomial prefactor. -/
theorem eventually_worstCaseCoveringNumber_rate :
    ∀ᶠ d : ℕ in atTop, (2 : ℝ≥0∞) ^ d ≤ (worstCaseCoveringNumber d : ℝ≥0∞) ∧
      (worstCaseCoveringNumber d : ℝ≥0∞) ≤ ENNReal.ofReal ((2 : ℝ) ^ d * (d : ℝ) ^ 3) :=
  by sorry

end

end HadwigerChallenge
