#!/bin/bash
#SBATCH --partition=rome_normal
#SBATCH --ntasks=2
#SBATCH --mem=0

# Slurm 배치 스크립트 자동 생성 및 제출 함수
submit_sdf_slurm_job() {
    local job_index=$1
    local delay=$2

    # 경로 설정
    batch_script_name="pdb_$job_index.sh"

    # Slurm 배치 스크립트 생성
    cat <<EOT > $batch_script_name
#!/bin/bash
#SBATCH --ntasks=2
#SBATCH --partition=rome_short
#SBATCH --job-name=MJ_pdb_$job_index
#SBATCH --output=MJ_pdb_$job_index.out

module load cuda/11.3

python=/appl/anaconda3/envs/VS_env/bin/python  # python for Akscore2 & RTMScore

mol2pdb=/home/appl/git-repo/AKScore2/convert_mol2pdb.py

PATH_pdb=/home/minji/TRIM28/PHD-Bromo2/pdb/$job_index
PATH_mol2=/home/minji/TRIM28/PHD-Bromo2/mol2/$job_index

while read line
do
    echo "\${line} mol2 to pdb conversion is starting"
    
    # mol2 파일 경로
    mol2_file="\${PATH_mol2}/\${line}.mol2"
    
    # pdb 파일 이름 생성
    pdb_file="\${PATH_pdb}/\${line}.pdb"  # 같은 경로에 저장

    # mol2pdb 스크립트 실행
    \$python \$mol2pdb -l \$mol2_file -o \$pdb_file

    echo "\${line} mol2 to pdb conversion is finished"
done < lig_list$job_index

echo "Completed processing directory number: $job_index"
EOT

    sbatch "$batch_script_name"
    sleep "$delay"  # 지연 시간
}

# 3부터 10까지 Slurm 작업 제출 (각각 120초 간격)
for i in {31..42}; do
    submit_sdf_slurm_job "$i" 120
done

