#!/bin/bash

# 분석 대상 디렉토리 (예: /home/minji/real_DUX4/output/3 등)
TARGET_DIR="/home/minji/real_DUX4/output/6"

# 결과 저장
OUTPUT_CSV="dlg_run_counts.csv"
echo "filename,nrun_count" > "$OUTPUT_CSV"

# .dlg 파일 순회하면서 "RANKING" 등장 횟수 카운트
for file in "$TARGET_DIR"/*.dlg; do
    fname=$(basename "$file")
    count=$(grep -c "RANKING" "$file")
    echo "$fname,$count" >> "$OUTPUT_CSV"
done

echo "✅ Done. Result saved to $OUTPUT_CSV"

