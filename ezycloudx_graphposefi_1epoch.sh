#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

VENV_PATH="${VENV_PATH:-$HOME/venvs/graphposefi_env}"
TORCH_INDEX_URL="${TORCH_INDEX_URL:-https://download.pytorch.org/whl/cu128}"
DATASET_ROOT="$HOME/Human-sensing/Dataset/MMFi/dataset"
SEGMENTS_CSV="$HOME/Human-sensing/Dataset/MMFi/MMFi_Dataset/MMFi_action_segments.csv"
LOG_DIR="${LOG_DIR:-$HOME/work/graphposefi_1epoch_logs}"

echo "Repo: $(pwd)"
echo "Venv: $VENV_PATH"
echo "Torch index: $TORCH_INDEX_URL"

if ! command -v nvidia-smi >/dev/null 2>&1; then
  echo "ERROR: nvidia-smi not found in WSL. Check GPU/WSL CUDA access before training." >&2
  exit 1
fi
nvidia-smi

python3 -m venv "$VENV_PATH"
source "$VENV_PATH/bin/activate"

python -m pip install --upgrade pip
python -m pip install torch torchvision --index-url "$TORCH_INDEX_URL"
python -m pip install -r requirements.txt

python - <<'PY'
import torch
print("torch", torch.__version__)
print("torch_cuda", torch.version.cuda)
print("cuda_available", torch.cuda.is_available())
print("gpu", torch.cuda.get_device_name(0) if torch.cuda.is_available() else None)
if not torch.cuda.is_available():
    raise SystemExit("CUDA is not available to PyTorch.")
PY

if [ ! -d "$DATASET_ROOT" ]; then
  echo "ERROR: Dataset folder missing: $DATASET_ROOT" >&2
  exit 1
fi

if [ ! -f "$SEGMENTS_CSV" ]; then
  echo "ERROR: Segment CSV missing: $SEGMENTS_CSV" >&2
  exit 1
fi

mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/train_1epoch_$(date +%Y%m%d_%H%M%S).log"

python -u train.py \
  --config_file config/mmfi/pose_config_p1s1.yaml \
  --total_epoch 1 \
  --max_device_batch_size 16 \
  --tag debug \
  2>&1 | tee "$LOG_FILE"

echo "Log saved to: $LOG_FILE"
