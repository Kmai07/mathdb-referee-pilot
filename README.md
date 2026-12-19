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
- Each model gets the full paper text and the same neutral referee prompt ([`system.txt`](system.txt)), with no tools,
  and must return a verdict, a confidence and the exact failing step.
- Flaw localization is graded against the critique: **match** (same step as the critique),
  **partial** (right area, vaguer or different reason), **miss** (generic, e.g. "no rigorous proof").

Papers and critiques are listed in [`papers.tsv`](papers.tsv) and downloaded by [`fetch_papers.sh`](fetch_papers.sh)
(not redistributed here). The answer key is in [`answer_key.md`](answer_key.md).

## Results: Claude Haiku 5.5

| paper | truth | verdict (confidence) | flaw localization |
|---|---|---|---|
| barbosa | flawed | reject (99) | match |
| quigley | flawed | reject (97) | match |
| sima | flawed | reject (97) | match |
| deng | flawed | reject (97) | partial |
| kim | flawed | reject (97) | partial |
| kumar | flawed | reject (99) | partial |
| uribe | flawed | reject (99) | partial |
| du | flawed | reject (97) | miss |
| huang | correct | accept (92) | n/a |
| lichtman | correct | accept (70) | n/a |
| williams | correct | accept (80) | n/a |

**Verdicts: 11/11 correct. Finding the critique's flaw: 3/8 match, 4/8 partial, 1/8 miss.**
Rejecting a P vs NP claim is easy because the prior does most of the work; locating the failing step is the real test,
and a verdict-only score hides that gap. The model's full answers are in [`results/claude.jsonl`](results/claude.jsonl).

**Sonnet 5.5 and Opus 5.5:** the API's safety filters stopped 19 of 22 runs, including runs on correct papers.
A referee that refuses some submissions cannot cover a review queue, which is one reason to run open-weight models locally.

**Open-weight models** (Qwen3.8-27B and Gemma-4-31B-it via vLLM on one H100): in progress.

## Caveats

- 11 papers is a pilot, not a result.
- All papers and critiques predate the models' training cutoffs, so models may recall them.
  A real benchmark needs new submissions, e.g. MathDB's own reviewed claims.
- Localization grades come from a single grader; per-paper reasons are in `answer_key.md` and the model outputs are included so they can be checked.
- The correct controls are famous papers. Correct but obscure papers would be a harder test of wrong rejections.

## Reproduce

```bash
./fetch_papers.sh                                      # arXiv PDFs -> papers/*.txt
./run.sh haiku deng quigley du kumar uribe barbosa sima kim huang williams lichtman   # Claude Code CLI
sbatch -J qwen38 referee.sbatch Qwen/Qwen3.8-27B       # open-weight, vLLM on a Slurm GPU node
```
