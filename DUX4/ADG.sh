#!/bin/bash

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    # job_file_name="output/$job_index/docking_tasks_chunk_$job_index.txt"
    batch_script_name="slurm_job_files/ADG_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --partition=g4090_short
#SBATCH --ntasks=2
# #SBATCH --nodelist=gpu8
#SBATCH --gres=gpu:1
#SBATCH --job-name=DUX4_job$job_index
#SBATCH --output=log/DUX4_job${job_index}.out

echo "Start processing at \$(date)"

module load docking/autodock-gpu

autodock_gpu_128wi --filelist output/$job_index/resumable_tasks_chunk_$job_index.txt --nrun 50 -x 0
end_time=\$(date +%s)
echo "Time taken for \$((end_time - start_time)) seconds"
EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"  # 지연 시간
}

# 0부터 41까지 Slurm 작업 제출
for i in 15; do
    submit_slurm_job "$i" 0.1  # 600초(10분) 간격으로 작업 제출
done

