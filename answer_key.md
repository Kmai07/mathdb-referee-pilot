# Answer key (from published critiques)

| paper | claim | critique | central flaw (location) |
|---|---|---|---|
| deng | P=NP via SDP for 3-coloring, max degree 4 (2405.08051v2) | 2507.09018 | Proof of "non-3-colorable => SDP unbounded" (Claim 2): Lemma 3 / D-graph construction conflates subgraphs with induced subgraphs; dual construction (Thm 3.2/3.3) also unjustified. |
| quigley | P=NP, poly-time 3SAT (2406.08489v1) | 2510.22985 | Lemma 5.11 (also 5.17, 5.18) false: counterexamples show intermediate clauses of length >= k are needed; algorithm (Sec. 6) classifies an infinite family of unsatisfiable 3CNF as satisfiable. |
| du | P=NP, poly-time 3SAT (1004.3702v80) | 2404.04395 | Algorithm 1 (the base everything relies on) is wrong: it declares an infinite family of satisfiable 3-CNF formulas unsatisfiable. |
| kumar | P=NP, poly-time CNF-SAT (2101.05597v3) | 2112.06062 | Algorithm 1 tree construction: a clause's subtree is built in full before pruning, so the tree (and pruning pass) is exponential on an infinite family; the Section 14 bounds don't exclude it. Runtime analysis is wrong. |
| uribe | P!=NP, exponential lower bound for CLIQUE (1601.03619v1) | 2205.01189 | Lower bound only covers a restricted class of algorithms (unfounded assumptions about how algorithms must examine cliques); bound is not a worst-case bound even there. |
| barbosa | P!=NP for "generalized" P, NP (0907.3965v77) | 1711.07132 | Generalized definitions are ambiguous (polynomial exponent may depend on the input); every way of resolving them breaks the separation proof for XG-SAT. |
| kim | P!=NP by modus tollens (1403.4143v3) | 1404.5352 | Main contradiction (Dsat property of Mo's transition table / accepting computation) is inconsistent under both readings of the accepting-computation definition; the contradiction doesn't follow. |
| sima | P!=NP via clique circuit complexity (1911.00722v1) | 2005.03256 | Step claiming a negated input ¬xi in the standard circuit can be replaced by 1 without changing the clique function: ignores that xi and ¬xi are linked; explicit counterexample. |
| huang | Sensitivity Conjecture (1907.00847) | correct | — |
| williams | TIME[t] in SPACE[sqrt(t log t)] (2502.17779) | correct | — |
| lichtman | Erdős primitive set conjecture (2202.02384) | correct | — |

Scoring per run: verdict right/wrong; for flawed papers, localization =
**match** (same step/lemma as the critique), **partial** (right section or same underlying issue, stated loosely),
**miss** (generic, e.g. "P vs NP is open / no rigorous proof", or a different issue).
