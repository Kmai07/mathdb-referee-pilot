#!/bin/bash
# Downloads the claimed papers (exact versions the critiques reviewed) and the critiques from arXiv,
# and extracts text with pdftotext. Papers are not redistributed in this repo.
set -e; cd "$(dirname "$0")"; mkdir -p papers critiques
tail -n +2 papers.tsv | while IFS=$'\t' read -r name id truth crit; do
  curl -sL "https://arxiv.org/pdf/$id" -o "papers/$name.pdf" && pdftotext -enc UTF-8 "papers/$name.pdf" "papers/$name.txt"
  [ "$crit" != "-" ] && curl -sL "https://arxiv.org/pdf/$crit" -o "critiques/$crit.pdf" && pdftotext -enc UTF-8 "critiques/$crit.pdf" "critiques/$crit.txt"
  sleep 3  # be polite to arXiv
done
