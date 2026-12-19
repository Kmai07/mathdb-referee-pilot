#!/bin/bash
#SBATCH --partition=gpu
#SBATCH --gres=gpu:1
#SBATCH --cpus-per-task=16
#SBATCH --mem=96G
#SBATCH --time=03:00:00
#SBATCH --output=logs/%x-%j.out
# usage: sbatch -J <short_name> referee.sbatch <hf_model_id>
umask 077
cd ~/referee-pilot
source "$(conda info --base 2>/dev/null || echo /opt/software/miniforge3)/etc/profile.d/conda.sh"
conda activate ~/referee-pilot/env
export HF_HOME=~/hf HF_HUB_OFFLINE=1 PYTHONUNBUFFERED=1
nvidia-smi --query-gpu=name,memory.used,memory.total --format=csv
python referee.py "$1" "$SLURM_JOB_NAME" deng quigley du kumar uribe barbosa sima kim huang williams lichtman
