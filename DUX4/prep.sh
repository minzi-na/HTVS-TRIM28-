#!/bin/bash
#SBATCH --partition=rome_short    # cpu[5-8]
# #SBATCH --partition=milan_short    # cpu[9,10]
# #SBATCH --partition=skylake_short # cpu[1-4,11]
#SBATCH --ntasks=2 #cpu_core
#SBATCH --mem=0
#SBATCH --job-name=job_0
#SBATCH --output=job_0.out

####CPU 작업 명령어###
# 작업 시작 위치로 이동
#cd $SLURM_SUBMIT_DIR
#echo "현재 작업 위치: $(pwd)"

#시작시간 기록
start_time=$(date +%s)
echo "Start processing at $(date)"


###JOB command##

module load docking/autodock-gpu

=================CPU=========================================================================
#670 sec
file_for_docking=/home/minji/DUX4_HD1

#protein=real_6e8c.pdb
#screening_smis=/appl/DB/Molecule/Enamine/Screening/SMILES/modified.smi

#virtual-screening-preparation.py -p ${protein} -s ${screening_smis} -o ${file_for_docking} -c 1 --npts 40,40,40 --spacing 0.5 --gridcenter '71.678,2.499,16.811'  

################################################################################################
#41 sec
maps_fld=${file_for_docking}/real_6e8c.maps.fld
pdbqt_list=/appl/DB/Molecule/Enamine/Screening/enamine_screening_pdbqt.txt
output_dir=${file_for_docking}/output

make_job_file.py -m ${maps_fld} -l ${pdbqt_list} -o ${output_dir} -c 100000
=============================================================================================

################




# 작업 종료 시간 기록

end_time=$(date +%s)
echo finished at $(date)
                    
# 소요 시간 계산
elapsed_time=$((end_time - start_time))
echo "Time taken for $elapsed_time seconds"
