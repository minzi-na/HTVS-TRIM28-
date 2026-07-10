#!/bin/bash

submit_slurm_job() {
    local job_index=$1
    local delay=$2

    local batch_script_name="slurm_job_files/sdf_name_${job_index}.sh"
    mkdir -p "slurm_job_files" # 배치 스크립트 저장 디렉토리 생성
    mkdir -p "log" # Slurm 로그 파일 저장 디렉토리 생성

    local SDF_NAME_SCRIPT="/home/minji/DUX4_HD1/sdf_name.py" 
    local PYTHON_INTERPRETER="/appl/anaconda3/bin/python" 

    local input_base_dir="/home/minji/DUX4_HD1/sdf"
    local output_base_dir="/home/minji/DUX4_HD1/new_sdf"
    local current_input_dir="${input_base_dir}/${job_index}"
    local current_output_dir="${output_base_dir}/${job_index}"

    # 입력 디렉토리가 존재하지 않으면 경고 메시지를 출력하고 건너뜁니다.
    if [ ! -d "$current_input_dir" ]; then
        echo "Warning: Input directory does not exist for index ${job_index}, skipping: ${current_input_dir}"
        return # 함수를 종료하고 다음 job_index로 넘어갑니다.
    fi

    # 출력 디렉토리가 없으면 생성합니다.
    mkdir -p "$current_output_dir" 

    # --- Slurm 배치 스크립트 생성 ---
    # 이 부분의 SBATCH 지시어가 각 개별 Slurm 작업에 적용됩니다.
    cat <<EOT > "$batch_script_name"
#!/bin/bash
#SBATCH --partition=rome_short,skylake_short   # 이 작업이 실행될 Slurm 파티션
#SBATCH --ntasks=4                # 이 작업에 할당할 CPU 코어 수
#SBATCH --mem=0                   # 이 작업에 할당할 메모리 (0은 제한 없음)
#SBATCH --job-name=sdf_name_${job_index} # Slurm 작업명 (디렉토리 번호 포함)
#SBATCH --output=log/sdf_name_${job_index}.out # 표준 출력 저장 파일
#SBATCH --error=log/sdf_name_${job_index}.err   # 표준 에러 저장 파일

start_time=\$(date)
echo "--- Job starting for directory: ${current_input_dir} (Slurm Job ID: \$SLURM_JOB_ID) ---"
echo "Input directory: ${current_input_dir}"
echo "Output directory: ${current_output_dir}"

# 실제 Python 스크립트 실행
# 따옴표를 사용하여 경로에 공백이 있더라도 안전하게 전달
"${PYTHON_INTERPRETER}" "${SDF_NAME_SCRIPT}" "${current_input_dir}" "${current_output_dir}"

# Python 스크립트의 실행 성공 여부를 확인합니다.
if [ \$? -eq 0 ]; then
    echo "--- Processing for directory ${current_input_dir} completed successfully. ---"
else
    echo "--- Error: Processing for directory ${current_input_dir} failed. ---"
fi

end_time=\$(date +%s)
echo "Time taken for \$((end_time - start_time)) seconds"

EOT

    # Slurm 작업 제출
    echo "Submitting Slurm job for directory ${job_index} (Batch script: ${batch_script_name})..."
    sbatch "$batch_script_name"

    sleep "$delay" # 작업 제출 사이에 지연 시간을 둡니다.
}

for i in {20..35}; do # 예시처럼 39, 40, 41만 실행
    submit_slurm_job "$i" 0.1 # 0.1초 간격으로 작업 제출
done

echo "----------------------------------------"
echo "All sdf_name jobs submitted at: $(date)"
echo "You can check job status with 'squeue -u your_username' and results in log/sdf_name_*.out"
