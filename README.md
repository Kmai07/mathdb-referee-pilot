# Can a model referee a claimed proof of an open problem?

A small pilot for a refereeing track in the [MathDB](https://mathdb.com) Frontier Benchmark.
Most math benchmarks test models as **solvers**. MathDB now also receives **claimed solutions**
to open problems, which someone has to review. This pilot tests models as **referees**:
given a claimed proof, can a model reject it, and can it find the step that actually fails?

## Setup

- **8 flawed claims**: claimed proofs of P = NP or P ≠ NP that have a published arXiv critique.
  The critique is the answer key, and each claim uses the exact arXiv version its critique reviewed.
- **3 correct controls**: real breakthroughs (Huang's sensitivity theorem, Lichtman's proof of the
  Erdős primitive set conjecture, Williams' square-root space simulation), to measure wrong rejections.
- Every model gets the full paper text and the same neutral referee prompt ([`system.txt`](system.txt)), with no tools,
  and must return a verdict, a confidence and the exact failing step.
- Flaw localization is graded against the critique: **match** (same step or same counterexample as the critique),
  **partial** (right area, vaguer or different reason), **miss** (generic, a different issue, or an artifact).

Papers and critiques are listed in [`papers.tsv`](papers.tsv) and downloaded by [`fetch_papers.sh`](fetch_papers.sh)
(not redistributed here). The answer key is in [`answer_key.md`](answer_key.md).

Models: Claude Haiku 5.5 (Claude Code CLI); Qwen3.8-27B and Gemma-4-31B-it (vLLM, one H100 each,
sampling from each model's own generation config). Claude Sonnet 5.5 and Opus 5.5 were attempted but mostly blocked (below).

## Results

**Verdicts are easy; finding the flaw is not.**

| | Haiku 5.5 | Gemma-4-31B | Qwen3.8-27B |
|---|---|---|---|
| Correct verdicts (of 11) | **11** | **11** | 10 (no answer on Lichtman) |
| Flaw found: match / partial / miss (of 8) | 4 / 3 / 1 | 3 / 3 / 2 | 4 / 2 / 2 |
| Confidence on correct papers | 97, 80, **55** | 100, 100, 95 | 98, 72, none |

Per paper (localization):

| paper | Haiku | Gemma | Qwen |
|---|---|---|---|
| barbosa | match | match | match |
| quigley | match | match | match (explicit counterexample to Lemma 5.17) |
| sima | match | match | match (explicit counterexample circuit) |
| kumar | partial | partial | match (the critique's own counterexample family) |
| uribe | match | miss (≠ artifact) | partial (led with ≠ artifact) |
| deng | partial | partial | partial |
| kim | partial | partial (led with ≠ artifact) | miss (≠ artifact) |
| du | miss | miss | miss |

Findings:

1. **Verdict accuracy hides the real gap.** All three models reject every flawed P vs NP claim (the prior does most of the work),
   but each finds the critique's flaw on only 3-4 of 8. No model found the flaw in Du's algorithm.
2. **Models disagree on which flaws they find.** Qwen matched Kumar and gave explicit counterexamples where others were vague;
   Haiku matched Uribe. At least one model matched 5 of 8 papers.
3. **Confidence is not calibrated.** Gemma reports 100 on almost everything. Haiku gave Lichtman's correct proof only 55.
4. **Token budgets decide whether you get an answer.** With 24k output tokens, Qwen gave no verdict on 4 of 11 papers,
   including 2 of 3 correct ones. With 96k tokens it answered 3 of those 4 but still ran out on Lichtman's correct proof.
   A fixed budget fails hardest exactly on long, correct papers.
5. **PDF text extraction invents errors.** The PDFs draw ≠ as "=" plus a slash, and the slash is lost in extraction,
   so "P ≠ NP" reads as "P = NP". Gemma and Qwen reported this as a fatal flaw on Uribe or Kim.
   A real referee pipeline should read LaTeX source, not PDF text.
6. **API safety filters block refereeing.** Claude Sonnet 5.5 and Opus 5.5 were stopped by cyber/cryptanalysis safeguards on
   19 of 22 runs, including correct papers (some blocks may be a cascade after the first flag). A referee that refuses
   some submissions cannot cover a review queue; open-weight models on local hardware avoid this.

Full answers: [`results/claude.jsonl`](results/claude.jsonl), [`results/open_weight.jsonl`](results/open_weight.jsonl).
The Haiku results are from UTF-8 text; the blocked Sonnet/Opus attempts used an earlier Latin-1 extraction.

## Caveats

- 11 papers is a pilot, not a result.
- All papers and critiques predate the models' training cutoffs, so models may recall them.
  A real benchmark needs new submissions, e.g. MathDB's own reviewed claims.
- Localization grades come from a single grader; the reasons are in `answer_key.md` and every model answer is included so they can be checked.
- The correct controls are famous papers. Correct but obscure papers would be a harder test of wrong rejections.
- One sample per model per paper.

## Reproduce

```bash
./fetch_papers.sh                                      # arXiv PDFs -> papers/*.txt (UTF-8)
./run.sh haiku deng quigley du kumar uribe barbosa sima kim huang williams lichtman   # Claude Code CLI
sbatch -J qwen38 referee.sbatch Qwen/Qwen3.8-27B       # vLLM on a Slurm GPU node
KV_DTYPE=fp8 sbatch -J gemma4 referee.sbatch google/gemma-4-31B-it
MAX_LEN=131072 MAX_TOKENS=96000 PAPERS="deng quigley williams lichtman" sbatch -J qwen38long referee.sbatch Qwen/Qwen3.8-27B
node parse_open.js qwen38                              # robust re-parse of open-weight answers
```
