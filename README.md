# Fractional illumination and the optimal exponential rate in Hadwiger’s covering conjecture

A Lean 4 formalization of the main results of the preprint [Fractional illumination and the optimal exponential rate in Hadwiger’s covering conjecture](https://arxiv.org/abs/2609.23913v1) by Yegor Gorodzha. The formalization is registered in the [Palomar registry](https://palomar-registry.org/entry?id=PALOMAR-2026-12-08-000048) as `PALOMAR-2026-12-08-000048`.

## Results

Hadwiger’s covering conjecture asks whether every convex body in $\mathbb R^d$ can be covered by $2^d$ smaller positive homothetic copies of itself. The cube shows that $2^d$ cannot be lowered. Before this work the best upper bound was $(4-\varepsilon)^d$, from Campos, van Hintum, Morris, and Tiba combined with the resolution of Bourgain’s slicing problem.

For a convex body with nonempty interior, a unit direction $u$ illuminates a boundary point $x$ if $x+tu$ lies in the interior for some $t>0$. Naszódi’s fractional illumination number is the least total weight of finitely many weighted directions such that, at every boundary point, the illuminating directions carry weight at least one.

1. **Theorem 1.** In every positive dimension $d$, every convex body with nonempty interior has fractional illumination number at most $2^d$, with equality exactly for parallelotopes. This proves Naszódi’s 2009 conjecture together with its equality case.
2. **Theorem 2.** For all sufficiently large $d$, every convex body in $\mathbb R^d$ with nonempty interior can be covered by at most $2^d(d\log d+d\log\log d+23d)$ smaller positive homothetic copies of itself.
3. **Optimal exponential rate.** For all sufficiently large $d$, the worst case $H(d)$ satisfies $2^d\le H(d)\le 2^d d^3$, so $H(d)=2^{d+O(\log d)}$.

Hadwiger’s conjecture itself, the bound $2^d$ in every dimension, is not proved: the bound of Theorem 2 exceeds $2^d$ by a factor of order $d\log d$.

## Differences from the preprint

- Mathlib’s `ConvexBody` allows empty interior, so every statement assumes nonempty interior explicitly.
- Theorem 1 is stated for $d>0$.
- The preprint writes the remainder in Theorem 2 as $O(d)$; the formalization proves it with the constant $23$.
- The preprint’s $H(d)=2^{d+O(\log d)}$ is stated as the explicit eventual bounds $2^d\le H(d)\le 2^d d^3$.
- The Danzer–Grünbaum equality case for antipodal sets, which the preprint cites, is proved here by a packing argument and an induction on facets.

## Repository layout

| File | Contents |
| --- | --- |
| [`HadwigerChallenge.lean`](HadwigerChallenge.lean) | The three main statements and the definitions they use, importing only Mathlib. This is the file to audit. |
| [`HadwigerSolution.lean`](HadwigerSolution.lean) | The same statements, proved from the library. |
| [`Hadwiger/Statements.lean`](Hadwiger/Statements.lean) | The library’s copy of the definitions. The comparator checks that it agrees with the challenge. |
| [`Hadwiger/Energy.lean`](Hadwiger/Energy.lean), [`Hadwiger/Minimization.lean`](Hadwiger/Minimization.lean) | Proposition 1: a covering measure from the minimum overlap energy. |
| [`Hadwiger/Illumination.lean`](Hadwiger/Illumination.lean) | Lemma 1: from covering measures to fractional illuminations. |
| [`Hadwiger/Rigidity.lean`](Hadwiger/Rigidity.lean) | Proposition 2 and Theorem 1. |
| [`Hadwiger/Antipodal.lean`](Hadwiger/Antipodal.lean), [`AntipodalPacking.lean`](Hadwiger/AntipodalPacking.lean), [`AntipodalFacet.lean`](Hadwiger/AntipodalFacet.lean), [`AntipodalEquality.lean`](Hadwiger/AntipodalEquality.lean) | The Danzer–Grünbaum equality case. |
| [`Hadwiger/Greedy.lean`](Hadwiger/Greedy.lean) | Lemma 2: the greedy covering bound. |
| [`Hadwiger/Covering.lean`](Hadwiger/Covering.lean) | Proposition 3: the explicit covering bound. |
| [`Hadwiger/Cube.lean`](Hadwiger/Cube.lean) | The cube lower bound $2^d$. |
| [`Hadwiger/Asymptotics.lean`](Hadwiger/Asymptotics.lean) | Theorem 2 and the optimal exponential rate. |

The proofs import results from [Lean Convex Geometry](https://github.com/egor1729/lean-convex-geometry), pinned to a fixed commit: covering numbers, covariograms, supporting hyperplanes, Straszewicz’s theorem, polytope facets, and the equality case of Brunn–Minkowski. [`formalization.yaml`](formalization.yaml) records the sources, the alignment with the preprint, and how the formalization was produced.

## Build and verify

```bash
lake exe cache get
lake build Hadwiger HadwigerSolution --wfail
lake test
lake lint
```

On Linux with bubblewrap, `bash scripts/verify-comparator.sh` checks the statements in `HadwigerChallenge.lean` against the proofs in `HadwigerSolution.lean`. It runs Lean’s kernel and the independent checkers nanoda and con-ron, and permits only the axioms `propext`, `Classical.choice`, and `Quot.sound`. There is no `sorry` outside the deliberate placeholders in the challenge. [GitHub Actions](.github/workflows/ci.yml) runs these checks together with an axiom audit, a kernel replay of every module, and validation of the metadata.

## Production and review

The formalization was written with AI agents under the author’s direction: GPT-6.2 Sol in OpenAI Codex for the proofs, and Claude Opus 5.5 in Claude Code for preparing the Palomar submission. The preprint’s Appendix A describes the AI involvement in finding the mathematics. The author has assessed the statements against the preprint; there has been no independent human review.

## License and citation

The project is licensed under [Apache 2.0](LICENSE). To cite the formalization, use the [citation file](CITATION.cff).
