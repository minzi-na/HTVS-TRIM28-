#!/bin/bash
# #SBATCH --partition=rome_veryshort    # cpu[5-8]
# #SBATCH --partition=milan_short    # cpu[9,10]
#SBATCH --partition=skylake_short # cpu[1-4,11]
#SBATCH --ntasks=2 #cpu_core
#SBATCH --mem=0
#SBATCH --nodelist=cpu11
#SBATCH --job-name=ro5_2
#SBATCH --output=ro5_2.out

# 작업 시작 시간 기록
start_time=$(date)
echo "Work started at: $start_time"

####CPU 작업 명령어###
# 작업 시작 위치로 이동
#cd $SLURM_SUBMIT_DIR
#echo "현재 작업 위치: $(pwd)"

python lipinski_PAINS.py
#python maccs.py
#python ecfp4_1048.py 
#python LightGBM.py
#python XGBoost.py
#python modify.py
#python3 os.py
#python lgbm_optuna2.py
#python xgb_optuna.py

#####################

# 작업 완료 시간 기록
end_time=$(date)
echo "Work completed at: $end_time"
