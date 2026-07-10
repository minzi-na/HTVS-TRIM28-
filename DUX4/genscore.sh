#!/bin/bash

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_sdf_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    batch_script_name="slurm_job_files/gen_${job_index}.sh"
    PATH_gen="/home/minji/real_DUX4/gen/$job_index"

    # 결과 파일이 존재하는지 확인
    if ls "${PATH_rtm}"/*_rtm 1> /dev/null 2>&1; then
        echo "Skipping job for directory number: $job_index (results already exist in $PATH_rtm)"
        return
    fi

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --ntasks=4
#SBATCH --partition=g4090_short
#SBATCH --job-name=MJ_gen_$job_index
#SBATCH --output=log/MJ_gen_$job_index.out
#SBATCH --gres=gpu:1 # GPU 수를 명확히 1개로 설정

start_time=\$(date) 
echo "Start processing directory number: $job_index at \$(date)"

module load cuda/11.3

python=/appl/anaconda3/envs/VS_env/bin/python  # python for Akscore2 & RTMScore
GenScore=/appl/git-repo/GenScore/example/genscore.py # running RTMScore

model_path=/appl/git-repo/GenScore/trained_models/GatedGCN_0.5_1.pth
pocket_pdb='home/minji/real_DUX4/real_DUX4_pocket_10.0.pdb'

PATH_sdf=/home/minji/real_DUX4/new_sdf/merged/$job_index
PATH_gen=/home/minji/real_DUX4/gen/$job_index

START_TIME=\$(date +%s)
for sdf_file in \${PATH_sdf}/*.sdf; do
    
    file_name=\$(basename "\$sdf_file" .sdf)  # 같은 경로에 저장
    gen_file="\${PATH_gen}/\${file_name}_gen"   
   
    if [ -f "\$gen_file" ]; then
        echo "Skipping already processed file: \$gen_file"
        continue
    fi

    # Run GenScore appl/git-repo/GenScore/example 참고
    \$python \$GenScore -p \${pocket_pdb} -l \$sdf_file -e gatedgcn -m \$model_path -o \$gen_file
done 

end_time=\$(date)
echo "Completed processing directory number: $job_index at \$(date)"

EOT

    # Slurm 작업 제출
    sbatch "$batch_script_name"
    sleep "$delay"  # 지연 시간
}

# 3부터 10까지 Slurm 작업 제출 (각각 120초 간격)
for i in {0..9}; do
    submit_sdf_slurm_job "$i" 0.1  # 120초(2분) 간격으로 작업 제출
done

