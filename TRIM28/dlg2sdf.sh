#!/bin/bash
#SBATCH --partition=milan_normal
#SBATCH --ntasks=2
#SBATCH --mem=0

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_sdf_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    batch_script_name="sdf_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --partition=milan_normal
#SBATCH --ntasks=2
#SBATCH --mem=0
#SBATCH --job-name=MJ_dlg2sdf_$job_index
#SBATCH --output=MJ_dlg2sdf_${job_index}.out

start_time=\$(date)
echo "Start processing directory number: $job_index at \$(date)"

# 변환 작업 수행
base_dlg_dir="/home/minji/TRIM28/PHD-Bromo2/dlg"
sub_dir="\$base_dlg_dir/$job_index"

if [ -d "\$sub_dir" ]; then
    for dlg_file in "\$sub_dir"/*.dlg; do
        if [ -f "\$dlg_file" ]; then
            sdf_file="\${dlg_file%.dlg}.sdf"
            if [ -f "\$sdf_file" ]; then
                echo "Skipping \$dlg_file, .sdf file already exists"
            else
                mk_export.py "\$dlg_file"
                echo "Converted \$dlg_file to .sdf"
            fi
        else
            echo "No .dlg files in \$sub_dir"
        fi
    done
else
    echo "Directory \$sub_dir does not exist"
fi

end_time=\$(date)
echo "Completed processing directory number: $job_index at \$(date)"
EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"  # 지연 시간
}

# 20부터 42까지 Slurm 작업 제출 (각각 300초 간격)
for i in {31..42}; do
    submit_sdf_slurm_job "$i" 60  # 300초(5분) 간격으로 작업 제출
done

