#!/bin/bash

# 클리닝 스크립트 경로
CLEANER_SCRIPT="clean_task_file.py"

# 처리할 output 디렉토리들을 지정
# 예시: 0번부터 39번 디렉토리까지
for i in 15; do
    # 원본 작업 파일 경로
    input_file="/home/minji/DUX4_HD1/output/${i}/docking_tasks_chunk_${i}.txt"
    
    # 새로운 출력 파일 경로
    output_file="/home/minji/DUX4_HD1/output/${i}/resumable_tasks_chunk_${i}.txt"

    # 파일이 존재할 경우에만 클리닝 스크립트 실행
    if [ -f "$input_file" ]; then
        echo "Processing chunk ${i}..."
        python ${CLEANER_SCRIPT} --input "${input_file}" --output "${output_file}"
    else
        echo "Warning: ${input_file} not found, skipping."
    fi
done

echo "All task files have been cleaned."
