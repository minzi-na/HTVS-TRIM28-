#!/bin/bash
# #SBATCH --partition=g3090_veryshort # gpu[4-6]
# #SBATCH --partition=g4090_veryshort # gpu[7,8]
# #SBATCH --partition=a5000_veryshort # gpu [2,3]
# #SBATCH --partition=mix_short  # gpu 1
#SBATCH --partition=6000ada_short  # gpu 9
#SBATCH --ntasks=2
#SBATCH --mem=0
#SBATCH --gres=gpu:1
#SBATCH --job-name=Minji_RF
#SBATCH --output=Minji_RF.out


    
#시작시간 기록
start_time=$(date +%s)
echo "Start processing at $(date)"


###JOB command###

python RF.py
#python lgbm_optuna2.py
#python c.py
#python plt.py
#python predictor_validation.py
#python val_plt.py 
################




# 작업 종료 시간 기록

end_time=$(date +%s)
echo finished at $(date)
                    
# 소요 시간 계산
elapsed_time=$((end_time - start_time))
echo "Time taken for $elapsed_time seconds"
