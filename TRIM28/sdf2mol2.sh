#!/bin/bash
#SBATCH --partition=milan_normal
#SBATCH --ntasks=2
#SBATCH --mem=0

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_sdf_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    batch_script_name="mol2_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --ntasks=2
#SBATCH --mem=0
#SBATCH --partition=milan_normal
#SBATCH --job-name=MJ_AK2_$job_index
#SBATCH --output=MJ_AK2_$job_index.out

start_time=\$(date)
echo "Start processing directory number: $job_index at \$(date)"

# sdf 및 mol2 파일 경로 설정
PATH_gpuR=/home/minji/TRIM28/PHD-Bromo2/sdf/$job_index
PATH_mol2=/home/minji/TRIM28/PHD-Bromo2/mol2/$job_index

START_TIME=\$(date +%s)

# lig_list$job_index 파일에서 한 줄씩 읽으면서 obabel 명령어 실행
while read line; do
    echo "\${line} sdf to mol2 conversion is starting"
    
    # SDF 및 MOL2 파일 경로 생성
    sdf_file="\${PATH_gpuR}/\${line}_docked.sdf"
    mol2_file="\${PATH_mol2}/\${line}.mol2"

    # 경로 출력 (디버깅 목적)
    echo "SDF file: \$sdf_file"
    echo "MOL2 file: \$mol2_file"
    
    # SDF 파일 존재 여부 확인
    if [ -f "\$sdf_file" ]; then
        # obabel 명령어 실행
        obabel -i sdf "\$sdf_file" -o mol2 -O "\$mol2_file"
        if [ \$? -eq 0 ]; then
            echo "\${line} sdf to mol2 conversion is finished"
        else
            echo "Error converting \${line}"
        fi
    else
        echo "SDF file \${sdf_file} does not exist!"
    fi
done < lig_list$job_index

end_time=\$(date)
echo "Completed processing directory number: $job_index at \$(date)"

EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"  # 지연 시간
}

# 3부터 10까지 Slurm 작업 제출 (각각 120초 간격)
for i in {31..42}; do
    submit_sdf_slurm_job "$i" 120  # 120초(2분) 간격으로 작업 제출
done

