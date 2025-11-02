#!/bin/bash

# QUITE Performance Evaluation Script

# Make sure you execute this script in the QUITE root directory like: /root/exp/QUITE/

# Usage: bash ./scripts/evaluation.sh
QUERIES_PATH="/root/syy/QUITE/output/sqlstorm/rewritten_queries.json"
STORAGE_PATH="/root/syy/QUITE/experiments_results/sqlstorm/QUITE_sqlstorm_50queries_nofix.json"
FILTERED_PATH="/root/syy/QUITE/experiments_results/sqlstorm/filtered_QUITE_sqlstorm_50queries_nofix.json"
TIMEOUT=300

# Execute evaluation
python evaluation.py \
    -q "${QUERIES_PATH}" \
    -s "${STORAGE_PATH}" \
    -f "${FILTERED_PATH}" \
    -t ${TIMEOUT}