#!/bin/bash
#SBATCH --partition=g4090_short
#SBATCH --gres=gpu:1
#SBATCH --ntasks=2
#SBATCH --mem=0

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_sdf_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    batch_script_name="ak_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --ntasks=4
#SBATCH --partition=g4090_short
#SBATCH --gres=gpu:1
#SBATCH --job-name=MJ_ak_$job_index
#SBATCH --output=MJ_ak_$job_index.out
#SBATCH --mem=0

start_time=\$(date)
echo "Start processing directory number: $job_index at \$(date)"

module load cuda/11.3

python=/appl/anaconda3/envs/VS_env/bin/python  # python for Akscore2 & RTMScore
Akscore2=/home/appl/git-repo/AKScore2/run.py     # running Akscore2

protein_pdb='PHD-Bromo_prep.pdb'

PATH_pdb=/home/minji/TRIM28/PHD-Bromo2/pdb/merged/$job_index
PATH_ak2=/home/minji/TRIM28/PHD-Bromo2/ak2/$job_index

START_TIME=\$(date +%s)
for pdb_file in \${PATH_pdb}/*.pdb; do

    file_name=\$(basename "\$pdb_file" .pdb)
    ak2_file="\${PATH_ak2}/\${file_name}_ak2.csv"

    # 이미 결과 파일이 존재하는지 확인
    if [ -f "\$ak2_file" ]; then
        echo "Skipping already processed file: \$ak2_file"
        continue
    fi

    #run AK2
    \$python \$Akscore2 -r \${protein_pdb} -l \$pdb_file -s akscore2_dockc -o \$ak2_file \\
    -ndw /home/appl/git-repo/AKScore2/model_weights/akscore2_nondock_weights.pth \\
    -dsw /home/appl/git-repo/AKScore2/model_weights/akscore2_docks_weights.pth \\
    -dcw /home/appl/git-repo/AKScore2/model_weights/akscore2_dockc_weights.pth \\
    --batch_size 128 --num_workers 4 --device gpu >/dev/null 2>&1

    echo "Processed: \$pdb_file"
done

end_time=\$(date)
echo "Completed processing directory number: $job_index at \$(date)"

EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"  # 지연 시간
}

# 3부터 10까지 Slurm 작업 제출 (각각 120초 간격)
for i in 19 20 29 30 36 38 39 40 41; do
    submit_sdf_slurm_job "$i" 60
done

