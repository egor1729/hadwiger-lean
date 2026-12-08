# Fractional illumination and the optimal exponential rate in Hadwiger’s covering conjecture

A Lean 4 formalization of the main results of the preprint [arXiv:2609.23913](https://arxiv.org/abs/2609.23913v1), registered in Palomar as [`PALOMAR-2026-12-08-000048`](https://palomar-registry.org/entry?id=PALOMAR-2026-12-08-000048).

- **Theorem 1.** For $d>0$, every convex body in $\mathbb R^d$ with nonempty interior has fractional illumination number at most $2^d$, with equality exactly for parallelotopes. This proves Naszódi’s conjecture.
- **Theorem 2.** For all sufficiently large $d$, every such body can be covered by at most $2^d(d\log d+d\log\log d+23d)$ smaller positive homothetic copies of itself, and the worst case satisfies $2^d\le H(d)\le 2^d d^3$.

This determines the exponential rate in Hadwiger’s covering conjecture; the conjecture itself, the bound $2^d$, is not proved. The statements to audit are in [`HadwigerChallenge.lean`](HadwigerChallenge.lean), which imports only Mathlib. Differences from the preprint, sources, and how the formalization was produced (with GPT-6.2 Sol and Claude Opus 5.5, self-assessed) are recorded in [`formalization.yaml`](formalization.yaml). The proofs use [Lean Convex Geometry](https://github.com/egor1729/lean-convex-geometry).

## Build and verify

```bash
lake exe cache get
lake build Hadwiger HadwigerSolution --wfail
lake test
lake lint
bash scripts/verify-comparator.sh  # Linux with bubblewrap
```

The comparator checks the challenge statements against [`HadwigerSolution.lean`](HadwigerSolution.lean) with Lean’s kernel and the independent checkers nanoda and con-ron, permitting only the standard axioms. [CI](.github/workflows/ci.yml) runs these checks.

Licensed under [Apache 2.0](LICENSE). To cite the formalization, use the [citation file](CITATION.cff).
