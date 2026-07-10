#!/bin/bash

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    job_file_name="job_file0$job_index"
    batch_script_name="run_adgpu_Batch_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --partition=g4090_short
#SBATCH --ntasks=2
#SBATCH --gres=gpu:2
#SBATCH --job-name=TRIM28_job$job_index
#SBATCH --output=TRIM28_job${job_index}_1.out

start_time=\$(date +%s)
echo "Start processing at \$(date)"
autodock_gpu_128wi --filelist $job_file_name --nrun 50 --xmloutput 0
end_time=\$(date +%s)
echo "Time taken for \$((end_time - start_time)) seconds"
EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"  # 지연 시간
}

# 1부터 42까지 Slurm 작업 제출
for i in {1..2}; do
    submit_slurm_job "$i" 90  # 600초(10분) 간격으로 작업 제출
done

