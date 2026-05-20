# Quy trinh train HPE-Li tren FPT AI Cloud GPU Container

Tai lieu nay ghi lai cac buoc thao tac khi dung GPU Container tren FPT AI Cloud de train HPE-Li voi MMFi Lite.

## 1. Tao GPU Container tren FPT AI Cloud

Vao:

```text
https://ai.fptcloud.com/
```

Chon dich vu GPU Container.

Khi tao container, nen cau hinh:

```text
GPU: tuy goi thue, uu tien GPU co VRAM >= 16GB
Disk: toi thieu 50GB
HTTP port: 8000
TCP port: 22
```

Persistent disk:

```text
Volume capacity: 50GB hoac lon hon
Path: /workspace
```

Environment variables co the them:

```text
MMFI_DATASET_ROOT=/workspace/data/mmfi/dataset
HPE_LI_CHECKPOINT=/workspace/output
HPE_LI_EPOCHS=60
```

Neu chua chac, co the bo qua environment variables va export trong terminal sau.

## 2. Sau khi container running

Mo tab `Overview`.

Ghi lai cac thong tin:

```text
HTTP URL: https://<container-name>-8000.serverless.fptcloud.com
TCP endpoint: tcp-endpoint.serverless.fptcloud.com:<TCP_PORT>
```

Vi du:

```text
TCP endpoint: tcp-endpoint.serverless.fptcloud.com:35330
```

Mo HTTP URL de vao Jupyter Lab.

## 3. Mo terminal trong Jupyter Lab

Trong Jupyter Lab:

```text
File -> New -> Terminal
```

Kiem tra user:

```bash
whoami
```

Thuong se la:

```text
admin
```

Kiem tra thu muc:

```bash
pwd
```

Thuong se la:

```text
/home/admin
```

## 4. Cai SSH public key vao container

Tren may ca nhan, neu chua co SSH key, mo PowerShell va chay:

```powershell
ssh-keygen -t ed25519 -C "your_email@example.com"
```

Xem public key:

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub
```

Copy dong public key co dang:

```text
ssh-ed25519 AAAA... your_email@example.com
```

Trong Jupyter terminal cua FPT, chay:

```bash
mkdir -p ~/.ssh
```

```bash
chmod 700 ~/.ssh
```

Thay `<YOUR_PUBLIC_KEY>` bang public key cua ban:

```bash
echo '<YOUR_PUBLIC_KEY>' >> ~/.ssh/authorized_keys
```

```bash
chmod 600 ~/.ssh/authorized_keys
```

Vi du:

```bash
echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA... your_email@example.com' >> ~/.ssh/authorized_keys
```

## 5. Bat SSH server trong container

Trong Jupyter terminal:

```bash
sudo ssh-keygen -A
```

```bash
sudo mkdir -p /run/sshd
```

Kiem tra cau hinh SSH:

```bash
sudo /usr/sbin/sshd -t
```

Neu khong co output la on.

Chay SSH server nen:

```bash
sudo /usr/sbin/sshd -D -e > /tmp/sshd.log 2>&1 &
```

Kiem tra:

```bash
ps aux | grep '[s]shd'
```

Neu khong thay `sshd`, xem log:

```bash
cat /tmp/sshd.log
```

## 6. SSH tu may ca nhan vao container

Tren may ca nhan, mo PowerShell.

Dung TCP port ma FPT cung cap:

```powershell
ssh -p <TCP_PORT> admin@tcp-endpoint.serverless.fptcloud.com
```

Vi du:

```powershell
ssh -p 35330 admin@tcp-endpoint.serverless.fptcloud.com
```

Lan dau se hoi:

```text
Are you sure you want to continue connecting?
```

Nhap:

```text
yes
```

Neu vao duoc Ubuntu shell la SSH da thanh cong.

## 7. Upload dataset len FPT

Neu dataset nam tren may ca nhan:

```text
D:\MMFi_Lite.zip
```

Nen upload bang `sftp` vi co the tiep tuc thao tac ro rang hon `scp`.

Tren PowerShell may ca nhan:

```powershell
sftp -P <TCP_PORT> admin@tcp-endpoint.serverless.fptcloud.com
```

Vi du:

```powershell
sftp -P 35330 admin@tcp-endpoint.serverless.fptcloud.com
```

Trong man hinh `sftp>`:

```sftp
cd /workspace
```

```sftp
lcd D:/
```

```sftp
put MMFi_Lite.zip
```

Cho upload xong.

Neu bi dut mang va muon upload lai tu dau, trong SSH/Jupyter terminal tren FPT chay:

```bash
rm -f /workspace/MMFi_Lite.zip
```

Sau do upload lai.

Luu y:

- Upload 16GB dung mang ca nhan cua ban.
- Nen dung mang on dinh.
- Sau khi upload xong, giai nen tren server khong can mang ca nhan nua.

## 8. Cai unzip va giai nen dataset

Trong terminal FPT:

```bash
sudo apt update
```

```bash
sudo apt install -y unzip
```

Kiem tra:

```bash
which unzip
```

Tao thu muc dataset:

```bash
mkdir -p /workspace/data/mmfi/dataset
```

Giai nen:

```bash
unzip /workspace/MMFi_Lite.zip -d /workspace/data/mmfi/dataset
```

Kiem tra:

```bash
ls /workspace/data/mmfi/dataset/E01/S01/A01
```

Can thay:

```text
ground_truth.npy
wifi-csi
```

Kiem tra dung luong:

```bash
df -h /workspace
```

Neu disk gan day, nen tang persistent disk tren FPT len 50GB hoac lon hon.

## 9. Upload hoac clone code

### Cach A: clone tu GitHub

Neu container co `git`, chay:

```bash
cd /workspace
```

```bash
git clone https://github.com/cestthanh/HPE-Li-ECCV2024.git
```

```bash
cd /workspace/HPE-Li-ECCV2024
```

Chuyen nhanh:

```bash
git fetch
```

```bash
git switch exp/paper-b16-reproduce
```

### Cach B: neu chua co git

Cai git:

```bash
sudo apt update
```

```bash
sudo apt install -y git
```

Sau do clone nhu Cach A.

### Cach C: upload code bang sftp

Neu khong dung git, nen nen repo thanh zip tren may ca nhan roi upload vao:

```text
/workspace/HPE-Li-ECCV2024.zip
```

Sau do giai nen:

```bash
cd /workspace
```

```bash
unzip HPE-Li-ECCV2024.zip -d /workspace
```

## 10. Cai Python dependencies

Vao repo:

```bash
cd /workspace/HPE-Li-ECCV2024
```

Kiem tra Python:

```bash
python --version
```

Kiem tra GPU:

```bash
nvidia-smi
```

Cai pip neu can:

```bash
sudo apt install -y python3-pip
```

Cap nhat pip:

```bash
python -m pip install --upgrade pip
```

Quan trong: khong nen cai PyTorch CUDA qua moi so voi driver.

Neu FPT driver ho tro CUDA 12.4, cai PyTorch CUDA 12.4:

```bash
pip install torch==2.6.0 torchvision==0.21.0 --index-url https://download.pytorch.org/whl/cu124
```

Cai cac thu vien con lai:

```bash
pip install numpy scipy opencv-python-headless h5py mat73 scikit-learn tqdm pyyaml
```

Kiem tra PyTorch GPU:

```bash
python -c "import torch; print(torch.__version__); print(torch.version.cuda); print(torch.cuda.is_available()); print(torch.cuda.get_device_name(0) if torch.cuda.is_available() else None)"
```

Can thay:

```text
True
<ten GPU>
```

Neu thay loi:

```text
The NVIDIA driver on your system is too old
```

Thi da cai PyTorch CUDA qua moi. Can go va cai lai ban CUDA cu hon.

Go torch:

```bash
pip uninstall -y torch torchvision
```

Cai lai CUDA 12.4:

```bash
pip install torch==2.6.0 torchvision==0.21.0 --index-url https://download.pytorch.org/whl/cu124
```

## 11. Kiem tra config

Mo config:

```bash
nano /workspace/HPE-Li-ECCV2024/dataset_lib/config.yaml
```

Config B16:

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

Config B64 neu muon chay lai thuc nghiem B64:

```yaml
train_loader:
  batch_size: 64
  num_workers: 8
  pin_memory: true
val_loader:
  batch_size: 64
  num_workers: 8
  pin_memory: true
test_loader:
  batch_size: 16
  num_workers: 4
  pin_memory: true
```

## 12. Test nhanh 1 epoch

Vao repo:

```bash
cd /workspace/HPE-Li-ECCV2024
```

Dat bien moi truong:

```bash
export MMFI_DATASET_ROOT=/workspace/data/mmfi/dataset
```

```bash
export HPE_LI_CHECKPOINT=/workspace/output_test
```

```bash
export HPE_LI_EPOCHS=1
```

```bash
export HPE_LI_LOG_INTERVAL=50
```

Tao output:

```bash
mkdir -p /workspace/output_test
```

Chay:

```bash
python -u main.py 2>&1 | tee /workspace/output_test/test_1epoch.log
```

Kiem tra:

```bash
grep -E "dataset_root|device=|validation result|saving the model|test result|In noise Level" /workspace/output_test/test_1epoch.log
```

Neu thay:

```text
device=cuda
```

la da dung GPU.

## 13. Chay full training bang tmux

Cai tmux neu chua co:

```bash
sudo apt update
```

```bash
sudo apt install -y tmux
```

Tao session:

```bash
tmux new -s train_fpt
```

Trong tmux, chay:

```bash
cd /workspace/HPE-Li-ECCV2024
```

```bash
export MMFI_DATASET_ROOT=/workspace/data/mmfi/dataset
```

```bash
export HPE_LI_CHECKPOINT=/workspace/output
```

```bash
export HPE_LI_EPOCHS=60
```

```bash
export HPE_LI_LOG_INTERVAL=50
```

```bash
mkdir -p /workspace/output
```

Chay train:

```bash
python -u main.py 2>&1 | tee /workspace/output/train_60epochs.log
```

De thoat tmux ma van giu train chay:

```text
Ctrl+B
D
```

Vao lai:

```bash
tmux attach -t train_fpt
```

## 14. Theo doi train

Mo terminal khac trong Jupyter hoac SSH khac.

Xem GPU:

```bash
watch -n 2 nvidia-smi
```

Xem ket qua quan trong:

```bash
grep -E "validation result|saving the model|test result|In noise Level" /workspace/output/train_60epochs.log
```

Xem log moi nhat:

```bash
tail -n 80 /workspace/output/train_60epochs.log
```

Chi xem validation/test realtime:

```bash
tail -f /workspace/output/train_60epochs.log | grep --line-buffered -E "validation result|saving the model|test result|In noise Level"
```

## 15. Sau khi train xong

Khong train tap test.

Code se tu dong:

1. Train tren train set.
2. Validate moi epoch.
3. Luu `best.pt` khi validation `pck_20` tot hon.
4. Load best checkpoint.
5. Evaluate tren test set.

Kiem tra checkpoint:

```bash
ls -lh /workspace/output/OriginalHPE/0.0/best.pt
```

Kiem tra ket qua cuoi:

```bash
grep -E "validation result|saving the model|test result|In noise Level" /workspace/output/train_60epochs.log | tail -n 80
```

## 16. Dong goi ket qua tren FPT

Tao thu muc package:

```bash
mkdir -p /workspace/package_result
```

Copy checkpoint:

```bash
cp /workspace/output/OriginalHPE/0.0/best.pt /workspace/package_result/best.pt
```

Copy log:

```bash
cp /workspace/output/train_60epochs.log /workspace/package_result/train_60epochs.log
```

Copy config:

```bash
cp /workspace/HPE-Li-ECCV2024/dataset_lib/config.yaml /workspace/package_result/config.yaml
```

Kiem tra:

```bash
ls -lh /workspace/package_result
```

## 17. Tai ket qua ve may ca nhan

Tren PowerShell may ca nhan:

```powershell
mkdir "D:\Thesis_Docs\HPE-Li-ECCV2024\checkpoints\fpt_result"
```

Tai checkpoint:

```powershell
scp -P <TCP_PORT> admin@tcp-endpoint.serverless.fptcloud.com:/workspace/package_result/best.pt "D:\Thesis_Docs\HPE-Li-ECCV2024\checkpoints\fpt_result\best.pt"
```

Tai log:

```powershell
scp -P <TCP_PORT> admin@tcp-endpoint.serverless.fptcloud.com:/workspace/package_result/train_60epochs.log "D:\Thesis_Docs\HPE-Li-ECCV2024\checkpoints\fpt_result\train_60epochs.log"
```

Tai config:

```powershell
scp -P <TCP_PORT> admin@tcp-endpoint.serverless.fptcloud.com:/workspace/package_result/config.yaml "D:\Thesis_Docs\HPE-Li-ECCV2024\checkpoints\fpt_result\config.yaml"
```

Thay `<TCP_PORT>` bang port cua container.

## 18. Cac loi thuong gap

### SSH bi dong ngay lap tuc

Neu PowerShell bao:

```text
Connection closed by ... port ...
```

Kiem tra trong Jupyter terminal:

```bash
ps aux | grep '[s]shd'
```

Neu chua co `sshd`, chay lai:

```bash
sudo mkdir -p /run/sshd
```

```bash
sudo /usr/sbin/sshd -D -e > /tmp/sshd.log 2>&1 &
```

### Khong co unzip

Neu:

```text
unzip: not found
```

Chay:

```bash
sudo apt update
```

```bash
sudo apt install -y unzip
```

### Khong co git

Neu:

```text
git: not found
```

Chay:

```bash
sudo apt update
```

```bash
sudo apt install -y git
```

### PyTorch khong thay GPU

Kiem tra:

```bash
nvidia-smi
```

```bash
python -c "import torch; print(torch.__version__); print(torch.version.cuda); print(torch.cuda.is_available())"
```

Neu driver qua cu so voi PyTorch, cai lai PyTorch CUDA 12.4:

```bash
pip uninstall -y torch torchvision
```

```bash
pip install torch==2.6.0 torchvision==0.21.0 --index-url https://download.pytorch.org/whl/cu124
```

### Log dung lau nhung CPU/GPU van chay

Kiem tra:

```bash
ps aux | grep '[p]ython'
```

```bash
nvidia-smi
```

Neu CPU/GPU van co process Python thi van dang chay.

### Learning rate am hoac loss nan

Neu log co:

```text
lr: -0.00029
loss: nan
```

Can dung code da fix scheduler:

```python
lr_lambda=lambda epoch: max(
    0.0,
    1.0 - max(0, epoch + epoch_count - n_epochs) / float(n_epochs_decay + 1),
)
```

Sau khi fix, chay lai tu dau hoac dung best checkpoint da luu truoc khi NaN.

## 19. Khi nao duoc stop container

Chi stop container sau khi da tai ve:

```text
best.pt
train_60epochs.log
config.yaml
```

Neu chua tai ve ma stop container, can chac chan persistent disk van con du lieu.

De an toan, tai file ve may ca nhan truoc khi stop.
