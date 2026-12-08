# Lean Hadwiger

Lean 4 proofs of the main results in [Fractional illumination and the optimal exponential rate in Hadwiger’s covering conjecture](https://arxiv.org/abs/2609.23913v1).

The proofs import results from [Lean Convex Geometry](https://github.com/egor1729/lean-convex-geometry).

- In positive dimension $d$, the fractional illumination number of a full-dimensional convex body is at most $2^d$, with equality exactly for parallelotopes. See the [proof of Theorem 1](Hadwiger/Rigidity.lean).
- For all sufficiently large $d$, the worst-case covering number is at most $2^d(d\log d+d\log\log d+23d)$. This gives the optimal exponential rate. See the [proof of Theorem 2](Hadwiger/Asymptotics.lean).

## Build

```bash
lake exe cache get
lake build Hadwiger HadwigerSolution --wfail
lake test
lake lint
```

On Linux with bubblewrap, `bash scripts/verify-comparator.sh` checks the [main theorem statements](HadwigerChallenge.lean) against the [completed proofs](HadwigerSolution.lean). The build and proof checks also run in [GitHub Actions](.github/workflows/ci.yml).

The project is licensed under [Apache 2.0](LICENSE). To cite the formalization, use the [citation file](CITATION.cff).
