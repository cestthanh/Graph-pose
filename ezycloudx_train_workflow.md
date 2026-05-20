# Quy trinh train HPE-Li tren EzyCloudX

Tai lieu nay ghi lai cac buoc thao tac tu luc thue may EzyCloudX den luc train xong, luu checkpoint va log.

## 1. Ket noi vao may EzyCloudX

Tren may ca nhan, mo Remote Desktop Connection.

Nhap thong tin do EzyCloudX cung cap:

```text
Computer: <IP_OR_HOST>:<PORT>
User name: <USER>
Password: <PASSWORD>
```

Vi du:

```text
Computer: net2.thuepcpro.vn:29895
User name: ezycloudx-admin
```

Sau khi vao Windows cua may EzyCloudX, mo PowerShell.

## 2. Kiem tra GPU tren Windows

Chay:

```powershell
nvidia-smi
```

Can thay GPU hien ra, vi du:

```text
NVIDIA GeForce RTX 5060 Ti
CUDA Version: 13.2
```

Neu `nvidia-smi` khong chay duoc thi chua nen train.

## 3. Cai WSL Ubuntu 24.04

Trong PowerShell Admin, kiem tra distro co san:

```powershell
wsl --list --online
```

Cai Ubuntu 24.04:

```powershell
wsl --install -d Ubuntu-24.04
```

Neu PowerShell bao can restart, restart may EzyCloudX.

Sau khi restart, mo PowerShell lai va chay:

```powershell
wsl -d Ubuntu-24.04
```

Neu vao duoc Ubuntu, prompt se co dang:

```bash
ezycloudx-admin@ADMIN-PC:~$
```

## 4. Cai goi can thiet trong Ubuntu

Trong Ubuntu WSL, chay:

```bash
sudo apt update
```

```bash
sudo apt install -y git unzip tmux python3-pip python3-venv
```

Kiem tra GPU trong WSL:

```bash
nvidia-smi
```

## 5. Tao thu muc lam viec

Chay:

```bash
mkdir -p ~/work
```

```bash
cd ~/work
```

## 6. Tai code tu GitHub

Clone repo:

```bash
git clone https://github.com/cestthanh/HPE-Li-ECCV2024.git
```

Vao repo:

```bash
cd ~/work/HPE-Li-ECCV2024
```

Lay nhanh B16:

```bash
git fetch
```

```bash
git switch exp/paper-b16-reproduce
```

Kiem tra nhanh hien tai:

```bash
git branch --show-current
```

Can thay:

```text
exp/paper-b16-reproduce
```

## 7. Tao Python environment

Tao venv:

```bash
python3 -m venv ~/venvs/hpe_li_env
```

Kich hoat venv:

```bash
source ~/venvs/hpe_li_env/bin/activate
```

Cap nhat pip:

```bash
python -m pip install --upgrade pip
```

Cai PyTorch CUDA:

```bash
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu130
```

Cai cac thu vien con lai:

```bash
pip install numpy scipy opencv-python-headless h5py mat73 scikit-learn tqdm pyyaml
```

Kiem tra Python va GPU:

```bash
python -c "import torch; print(torch.__version__); print(torch.version.cuda); print(torch.cuda.is_available()); print(torch.cuda.get_device_name(0) if torch.cuda.is_available() else None)"
```

Can thay:

```text
True
NVIDIA GeForce RTX 5060 Ti
```

## 8. Dua dataset vao WSL

Neu file dataset dang nam o Windows:

```text
C:\Users\Administrator\Desktop\work\MMFi_Lite.zip
```

Thi trong Ubuntu WSL chay:

```bash
cp /mnt/c/Users/Administrator/Desktop/work/MMFi_Lite.zip ~/work/MMFi_Lite.zip
```

Lenh nay co the dung lau vi file lon.

Tao thu muc dataset:

```bash
mkdir -p ~/work/data/mmfi/dataset
```

Giai nen:

```bash
unzip ~/work/MMFi_Lite.zip -d ~/work/data/mmfi/dataset
```

Kiem tra dataset:

```bash
ls ~/work/data/mmfi/dataset/E01/S01/A01
```

Can thay cac file/thu muc nhu:

```text
ground_truth.npy
wifi-csi
```

Kiem tra dung luong:

```bash
du -sh ~/work/data/mmfi/dataset
```

## 9. Kiem tra config B16

Mo file config:

```bash
nano ~/work/HPE-Li-ECCV2024/dataset_lib/config.yaml
```

Config B16 nen co dang:

```yaml
train_loader:
  batch_size: 16
  num_workers: 8
  pin_memory: true
val_loader:
  batch_size: 8
  num_workers: 4
  pin_memory: true
test_loader:
  batch_size: 1
  num_workers: 4
  pin_memory: true
```

Luu y:

- Neu chay tren Windows truc tiep, nen de `num_workers: 0`.
- Neu chay trong WSL/Linux, co the de `num_workers: 8`.
- Khong nen tang len `32` neu RAM WSL chi khoang 13GB.

## 10. Test nhanh 1 epoch

Vao repo:

```bash
cd ~/work/HPE-Li-ECCV2024
```

Kich hoat venv neu chua kich hoat:

```bash
source ~/venvs/hpe_li_env/bin/activate
```

Dat bien moi truong:

```bash
export MMFI_DATASET_ROOT=~/work/data/mmfi/dataset
```

```bash
export HPE_LI_CHECKPOINT=~/work/output_b16_test
```

```bash
export HPE_LI_EPOCHS=1
```

```bash
export HPE_LI_LOG_INTERVAL=50
```

Tao thu muc output:

```bash
mkdir -p ~/work/output_b16_test
```

Chay test 1 epoch:

```bash
python -u main.py 2>&1 | tee ~/work/output_b16_test/test_b16_1epoch.log
```

Kiem tra log:

```bash
grep -E "dataset_root|device=|validation result|saving the model|test result|In noise Level" ~/work/output_b16_test/test_b16_1epoch.log
```

Neu thay:

```text
device=cuda
```

la dang chay GPU.

## 11. Chay full 60 epochs bang tmux

Dung `tmux` de train khong bi mat khi disconnect Remote Desktop.

Tao session:

```bash
tmux new -s train_b16
```

Trong tmux, chay tung dong:

```bash
cd ~/work/HPE-Li-ECCV2024
```

```bash
source ~/venvs/hpe_li_env/bin/activate
```

```bash
export MMFI_DATASET_ROOT=~/work/data/mmfi/dataset
```

```bash
export HPE_LI_CHECKPOINT=~/work/output_b16_full
```

```bash
export HPE_LI_EPOCHS=60
```

```bash
export HPE_LI_LOG_INTERVAL=50
```

```bash
mkdir -p ~/work/output_b16_full
```

Chay train full:

```bash
python -u main.py 2>&1 | tee ~/work/output_b16_full/train_b16_60epochs.log
```

De thoat tmux ma van giu train chay:

```text
Ctrl+B
D
```

Vao lai tmux:

```bash
tmux attach -t train_b16
```

## 12. Theo doi qua trinh train

Mo them terminal WSL khac, chay:

```bash
watch -n 2 nvidia-smi
```

Xem cac dong ket qua quan trong:

```bash
grep -E "validation result|saving the model|test result|In noise Level" ~/work/output_b16_full/train_b16_60epochs.log
```

Xem log moi nhat:

```bash
tail -n 80 ~/work/output_b16_full/train_b16_60epochs.log
```

Chi xem validation/test:

```bash
tail -f ~/work/output_b16_full/train_b16_60epochs.log | grep --line-buffered -E "validation result|saving the model|test result|In noise Level"
```

## 13. Sau khi train xong

Khong can train tap test.

Code se tu dong:

1. Train tren train set.
2. Chon best checkpoint theo validation `pck_20`.
3. Load `best.pt`.
4. Evaluate tren test set.

Kiem tra ket qua cuoi:

```bash
grep -E "validation result|saving the model|test result|In noise Level" ~/work/output_b16_full/train_b16_60epochs.log | tail -n 80
```

Kiem tra checkpoint:

```bash
ls -lh ~/work/output_b16_full/OriginalHPE/0.0/best.pt
```

## 14. Dong goi file can luu

Tao thu muc package:

```bash
mkdir -p ~/work/output_b16_full/package_b16
```

Copy best checkpoint:

```bash
cp ~/work/output_b16_full/OriginalHPE/0.0/best.pt ~/work/output_b16_full/package_b16/original_hpe_b16_best.pt
```

Copy train log:

```bash
cp ~/work/output_b16_full/train_b16_60epochs.log ~/work/output_b16_full/package_b16/train_full_60epochs_b16.log
```

Copy config:

```bash
cp ~/work/HPE-Li-ECCV2024/dataset_lib/config.yaml ~/work/output_b16_full/package_b16/config_b16.yaml
```

Kiem tra:

```bash
ls -lh ~/work/output_b16_full/package_b16
```

## 15. Copy ket qua ra Desktop Windows

Tao thu muc Desktop:

```bash
mkdir -p /mnt/c/Users/Administrator/Desktop/b16_results
```

Copy file:

```bash
cp ~/work/output_b16_full/package_b16/* /mnt/c/Users/Administrator/Desktop/b16_results/
```

Kiem tra:

```bash
ls -lh /mnt/c/Users/Administrator/Desktop/b16_results
```

Can co 3 file:

```text
config_b16.yaml
original_hpe_b16_best.pt
train_full_60epochs_b16.log
```

Sau do co the tai thu muc `b16_results` ve may ca nhan.

## 16. Thong so can ghi vao bao cao

Ghi lai:

```text
Model: OriginalHPE
Dataset: MMFi Lite
Split: random_split
Train samples: 224532
Eval samples: 96228
Batch size: train 16, val 8, test 1
GPU: NVIDIA GeForce RTX 5060 Ti 16GB
OS: Ubuntu 24.04 WSL2 tren EzyCloudX
Epochs: 60
Best checkpoint metric: validation pck_20
```

Ket qua B16 da chay:

```text
Best validation epoch: 45
Validation loss: 0.246
Validation pck_50: 80.824
Validation pck_20: 39.593
Validation mpjpe: 174.951
Validation pa_mpjpe: 96.210

Test noise level: 0.0
Test loss: 0.245
Test pck_50: 80.763
Test pck_40: 72.380
Test pck_30: 59.596
Test pck_20: 39.632
Test pck_10: 13.759
Test pck_5: 3.685
Test mpjpe: 174.681
Test pa_mpjpe: 96.359
```

## 17. Khi nao duoc tat may EzyCloudX

Chi tat may sau khi da copy du 3 file nay ve Desktop Windows hoac ve may ca nhan:

```text
original_hpe_b16_best.pt
train_full_60epochs_b16.log
config_b16.yaml
```

Neu dang train trong tmux, khong duoc restart Windows va khong chay:

```bash
wsl --shutdown
```

vi se dung qua trinh train.
