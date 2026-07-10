#!/bin/bash

# 재변환 작업을 제출하는 함수
submit_mol2pdb_job() {
    local job_index=$1
    local delay=$2

    # 입력 및 출력 경로 설정
    local input_path_file="/home/minji/DUX4_HD1/ak/merged/error/ak_${job_index}_mol2_paths.txt"
    local output_dir="/home/minji/DUX4_HD1/new_pdb/${job_index}"
    local batch_script_name="slurm_job_files/reprocess_mol2pdb_${job_index}.sh"

    # 입력 파일이 존재하지 않으면 건너뜁니다.
    if [ ! -f "$input_path_file" ]; then
        echo "경고: 입력 파일 '$input_path_file'를 찾을 수 없습니다. 건너뜁니다."
        return
    fi

    # 출력 디렉토리 생성
    mkdir -p "$output_dir"

    # Slurm 배치 스크립트 생성
    cat <<EOT > "$batch_script_name"
#!/bin/bash
#SBATCH --ntasks=2
#SBATCH --partition=a5000_veryshort
#SBATCH --gres=gpu:1
#SBATCH --job-name=reprocess_mol2pdb_$job_index
#SBATCH --output=log/reprocess_mol2pdb_$job_index.out
#SBATCH --mem=0

echo "Start reprocessing for index: $job_index at \$(date)"

# 기존 환경 설정 명령어 유지
module load cuda/11.3

# 파이썬 및 스크립트 경로 설정
python=/appl/anaconda3/envs/VS_env/bin/python
mol2pdb=/appl/git-repo/AKScore2/convert_mol2pdb.py

# 입력 경로 파일
INPUT_PATH_FILE="$input_path_file"
OUTPUT_DIR="$output_dir"

# mol2 경로 파일에서 한 줄씩 읽으면서 스크립트 실행
while read mol2_file; do
    if [ -f "\$mol2_file" ]; then
        file_name=\$(basename "\$mol2_file" .mol2)
        pdb_file="\${OUTPUT_DIR}/\${file_name}.pdb"
        
        echo "Converting \$mol2_file to \$pdb_file"
        
        # convert_mol2pdb.py 스크립트 실행
        \$python \$mol2pdb -l "\$mol2_file" -o "\$pdb_file"
        
        if [ \$? -eq 0 ]; then
            echo "\$file_name conversion finished"
        else
            echo "Error converting \$file_name"
        fi
    else
        echo "MOL2 file \${mol2_file} does not exist!"
    fi
done < "\$INPUT_PATH_FILE"

echo "Completed reprocessing for index: $job_index at \$(date)"

EOT

    # Slurm 작업 제출
    echo "Slurm 작업 제출: $batch_script_name"
    sbatch "$batch_script_name"
    sleep "$delay"
}

# 0부터 41까지의 모든 인덱스에 대해 작업 제출
for i in {3..41}; do
    submit_mol2pdb_job "$i" 0.1
done

echo "모든 재변환 작업이 제출되었습니다."
