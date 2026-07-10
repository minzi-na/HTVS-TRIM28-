#!/bin/bash

submit_sdf_slurm_job() {
    local job_index=$1
    local delay=$2

    # 입력 및 출력 파일 경로 설정
    local input_path_file="/home/minji/DUX4_HD1/ak/merged/error/ak_${job_index}_sdf_paths.txt"
    local output_dir="/home/minji/DUX4_HD1/new_mol2/${job_index}"
    local batch_script_name="slurm_job_files/reprocess_sdf2mol2_${job_index}.sh"

    # 입력 파일이 존재하지 않으면 건너뜁니다.
    if [ ! -f "$input_path_file" ]; then
        echo "경고: 입력 파일 '$input_path_file'를 찾을 수 없습니다. 건너뜁니다."
        return
    fi
    
    # 출력 디렉토리 생성 (이미 존재하면 건너뜁니다)
    mkdir -p "$output_dir"

    # Slurm 배치 스크립트 생성
    cat <<EOT > "$batch_script_name"
#!/bin/bash
#SBATCH --ntasks=2
#SBATCH --mem=0
#SBATCH --partition=milan_normal
#SBATCH --job-name=reprocess_mol2_$job_index
#SBATCH --output=log/reprocess_mol2_$job_index.out

start_time=\$(date)
echo "Start reprocessing for index: $job_index at \$(date)"

# 입력 및 출력 경로 설정
INPUT_PATH_FILE="$input_path_file"
OUTPUT_DIR="$output_dir"

# SDF 경로 파일에서 한 줄씩 읽으면서 obabel 명령어 실행
while read sdf_file; do
    if [ -f "\$sdf_file" ]; then
        file_name=\$(basename "\$sdf_file" .sdf)
        mol2_file="\${OUTPUT_DIR}/\${file_name}.mol2"
        
        echo "\$sdf_file to mol2 conversion is starting"
        
        # SDF 파일 존재 여부 확인
        if [ -f "\$sdf_file" ]; then
            # obabel 명령어 실행
            obabel -i sdf "\$sdf_file" -o mol2 -O "\$mol2_file"
            if [ \$? -eq 0 ]; then
                echo "\$file_name conversion is finished"
            else
                echo "Error converting \$file_name"
                # 오류 로그를 남길 수도 있습니다.
            fi
        else
            echo "SDF file \${sdf_file} does not exist!"
        fi
    fi
done < "\$INPUT_PATH_FILE"

end_time=\$(date)
echo "Completed reprocessing for index: $job_index at \$(date)"

EOT

    # Slurm 작업 제출
    echo "Slurm 작업 제출: $batch_script_name"
    sbatch "$batch_script_name"
    sleep "$delay"
}

# 0부터 41까지 Slurm 작업 제출 (각각 0.1초 간격)
for i in {11..41}; do
    submit_sdf_slurm_job "$i" 0.1
done

echo "모든 재변환 작업이 제출되었습니다."
