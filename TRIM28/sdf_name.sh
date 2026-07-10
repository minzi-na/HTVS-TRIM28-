#!/bin/bash
#SBATCH --partition=rome_normal
#SBATCH --ntasks=2
#SBATCH --mem=0
#SBATCH --job-name=sdf_naming4
#SBATCH --output=sdf_naming4.out
#SBATCH --error=sdf_naming4.err

start_time=$(date)
echo "Work started at: $start_time"

# 1부터 42까지의 디렉토리 처리
base_dir="/home/minji/TRIM28/PHD-Bromo2/new_sdf"
for i in $(seq 31 42); do
    sdf_directory="${base_dir}/${i}"
    if [ -d "$sdf_directory" ]; then
        echo "Processing directory: $sdf_directory"
        python sdf_name.py $sdf_directory
    else
        echo "Directory does not exist: $sdf_directory"
    fi
done

end_time=$(date)
echo "Work completed at: $end_time"

