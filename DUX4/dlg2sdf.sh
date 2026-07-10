#!/bin/bash

submit_sdf_slurm_job() {
    local job_index=$1
    local delay=$2
    
    script_name="slurm_job_files/sdf_$job_index.sh"

    cat <<EOT > $script_name
#!/bin/bash
#SBATCH --partition=rome_normal,milan_normal
#SBATCH --ntasks=2
#SBATCH --mem=0
# #SBATCH --nodelist=gpu5
#SBATCH --job-name=dlg2sdf_$job_index
#SBATCH --output=log/dlg2sdf_${job_index}.out

echo "Start: directory $job_index at \$(date)"

dlg_dir="/home/minji/real_DUX4/output/$job_index"
sdf_dir="/home/minji/real_DUX4/sdf/$job_index"
mkdir -p "\$sdf_dir"

[ -d "\$dlg_dir" ] || { echo "No directory \$dlg_dir"; exit 1; }

for dlg in "\$dlg_dir"/*.dlg; do
    [ -f "\$dlg" ] || { echo "No .dlg in \$dlg_dir"; continue; }

    sdf="\$sdf_dir/\$(basename "\${dlg%.dlg}.sdf")"
    [ -f "\$sdf" ] && { echo "Exists: \$sdf"; continue; }

    mk_export.py --all_dlg_poses -s "\$sdf" "\$dlg"
    status=\$?
    if [ \$status -ne 0 ]; then
        echo "❌ mk_export.py failed for \$dlg (exit code: \$status)" >&2
    else
        echo "✅ Successfully converted \$dlg"
    fi
done

echo "Done: directory $job_index at \$(date)"
EOT

    sbatch "$script_name"
    sleep "$delay"
}

# 0부터 10번 디렉토리까지 처리
for i in {31..38}; do
    submit_sdf_slurm_job "$i" 0.1
done

