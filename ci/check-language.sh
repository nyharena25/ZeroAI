#!/usr/bin/env bash
# Python is allowed only under workers/, inside sandboxed workers (AGENTS.md section 3,
# AG-32, OS-55). Fails on any tracked .py file elsewhere.
# Exit: 0 pass, 1 Python file outside workers/.
set -euo pipefail

mapfile -t found < <(git ls-files -- '*.py' ':(exclude)workers/**')
for f in "${found[@]}"; do
  echo "$f: Python outside workers/ (AG-32)"
done
echo "${#found[@]} Python files outside workers/"
(( ${#found[@]} == 0 ))
