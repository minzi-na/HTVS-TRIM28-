#!/bin/bash
# #SBATCH --partition=rome_short    # cpu[5-8]
#SBATCH --partition=skylake_short # cpu[2-4]
#SBATCH --ntasks=2 #cpu_core
#SBATCH --mem=0
#SBATCH --job-name=Minji_merge
#SBATCH --output=Minji_merge.out

# 작업 시작 시간 기록
start_time=$(date)
echo "Work started at: $start_time"

####CPU 작업 명령어###

#python mord.py
#python maccs.py
#python ecfp4_2048.py 
#python LightGBM.py
#python XGBoost.py
#python modify.py
python merged3.py
#python lgbm_optuna2.py
#python xgb_optuna.py

#####################

# 작업 완료 시간 기록
end_time=$(date)
echo "Work completed at: $end_time"
