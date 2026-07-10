#!/bin/bash
#SBATCH --partition=g4090_normal # gpu[2-4]
# #SBATCH --partition=a5000_short # gpu 5
# #SBATCH --partition=quadro_veryshort  # gpu 1
#SBATCH --ntasks=4
#SBATCH --mem=0
#SBATCH --gres=gpu:1
#SBATCH --job-name=MJ_HLD01
#SBATCH --output=MJ_HLD01_1.out

    
#시작시간 기록
start_time=$(date +%s)
echo "Start processing at $(date)"

###AutoDock-GPU 수행###
autodock_gpu_128wi --filelist job_file01 --nrun 50 --xmloutput 0
        
####

# 작업 종료 시간 기록

end_time=$(date +%s)
echo finished at $(date)
                    
# 소요 시간 계산
elapsed_time=$((end_time - start_time))
echo "Time taken for $elapsed_time seconds"
