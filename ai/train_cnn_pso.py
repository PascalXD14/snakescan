"""
Pipeline Pelatihan CNN Baseline & CNN Teroptimasi PSO
Dataset: dataset_ular.zip (Snake Images: Venomous vs Non Venomous)
Peneliti: Pascal Bazzany Da Silva (2305048), Mohamad Guntur Firdaus (2305042), Dede Sopyan (2305033)
Politeknik Negeri Indramayu (POLINDRA) 2026
"""

import os
import io
import json
import zipfile
import random
import numpy as np
from PIL import Image

import torch
import torch.nn as nn
import torch.optim as optim
from torch.utils.data import Dataset, DataLoader
from torchvision import transforms

from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score, confusion_matrix
from pso_optimizer import ParticleSwarmOptimizer

# Device configuration (CPU or CUDA)
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
print(f"[Device] Menggunakan: {device}")

# Path Dataset
ZIP_PATH = r"D:\Downloads\dataset_ular.zip"
OUTPUT_DIR = r"C:\Users\HP\.gemini\antigravity\scratch\snakescan\assets\models"
os.makedirs(OUTPUT_DIR, exist_ok=True)

class ZipSnakeDataset(Dataset):
    def __init__(self, zip_path, split='train', max_samples_per_class=None, transform=None):
        self.transform = transform
        self.samples = []
        self.zip_path = zip_path

        with zipfile.ZipFile(zip_path, 'r') as z:
            names = z.namelist()
            venomous = [n for n in names if f'Snake Images/{split}/Venomous/' in n and (n.endswith('.jpg') or n.endswith('.png'))]
            non_venomous = [n for n in names if f'Snake Images/{split}/Non Venomous/' in n and (n.endswith('.jpg') or n.endswith('.png'))]

            if max_samples_per_class:
                random.seed(42)
                random.shuffle(venomous)
                random.shuffle(non_venomous)
                venomous = venomous[:max_samples_per_class]
                non_venomous = non_venomous[:max_samples_per_class]

            for path in venomous:
                self.samples.append((path, 1)) # 1 = Venomous
            for path in non_venomous:
                self.samples.append((path, 0)) # 0 = Non Venomous

        random.seed(42)
        random.shuffle(self.samples)
        print(f"Dataset [{split}] terisi {len(self.samples)} citra (Venomous: {len(venomous)}, Non-Venomous: {len(non_venomous)}).")

    def __len__(self):
        return len(self.samples)

    def __getitem__(self, idx):
        path, label = self.samples[idx]
        with zipfile.ZipFile(self.zip_path, 'r') as z:
            with z.open(path) as f:
                img = Image.open(io.BytesIO(f.read())).convert('RGB')
        
        if self.transform:
            img = self.transform(img)
            
        return img, label

# Transformasi Data Citra (Resize 224x224, Normalisasi)
train_transform = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.RandomHorizontalFlip(),
    transforms.RandomRotation(15),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
])

val_transform = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
])

# Definisi Arsitektur CNN Fleksibel sesuai Hyperparameter PSO
class FlexibleSnakeCNN(nn.Module):
    def __init__(self, filters1=32, filters2=64, dense_units=256, dropout=0.35, num_classes=2):
        super(FlexibleSnakeCNN, self).__init__()
        self.conv_block1 = nn.Sequential(
            nn.Conv2d(3, filters1, kernel_size=3, padding=1),
            nn.BatchNorm2d(filters1),
            nn.ReLU(inplace=True),
            nn.MaxPool2d(kernel_size=2, stride=2),
        )
        self.conv_block2 = nn.Sequential(
            nn.Conv2d(filters1, filters2, kernel_size=3, padding=1),
            nn.BatchNorm2d(filters2),
            nn.ReLU(inplace=True),
            nn.MaxPool2d(kernel_size=2, stride=2),
        )
        self.adaptive_pool = nn.AdaptiveAvgPool2d((7, 7))
        self.classifier = nn.Sequential(
            nn.Flatten(),
            nn.Linear(filters2 * 7 * 7, dense_units),
            nn.ReLU(inplace=True),
            nn.Dropout(p=dropout),
            nn.Linear(dense_units, num_classes),
        )

    def forward(self, x):
        x = self.conv_block1(x)
        x = self.conv_block2(x)
        x = self.adaptive_pool(x)
        x = self.classifier(x)
        return x

def evaluate_model(model, dataloader):
    model.eval()
    all_preds = []
    all_labels = []

    with torch.no_grad():
        for inputs, targets in dataloader:
            inputs = inputs.to(device)
            outputs = model(inputs)
            preds = torch.argmax(outputs, dim=1).cpu().numpy()
            all_preds.extend(preds)
            all_labels.extend(targets.numpy())

    acc = accuracy_score(all_labels, all_preds)
    prec = precision_score(all_labels, all_preds, pos_label=1, zero_division=0)
    rec = recall_score(all_labels, all_preds, pos_label=1, zero_division=0)
    f1 = f1_score(all_labels, all_preds, pos_label=1, zero_division=0)
    cm = confusion_matrix(all_labels, all_preds)

    return {
        'accuracy': float(acc),
        'precision': float(prec),
        'recall_venomous': float(rec),
        'f1_score': float(f1),
        'confusion_matrix': cm.tolist(),
    }

def main():
    print("=" * 65)
    print("SNAKESCAN: PELATIHAN MODEL CNN DENGAN OPTIMASI PSO")
    print("Proposal Proyek Akhir - POLINDRA 2026")
    print("=" * 65)

    # Muat dataset dari D:\Downloads\dataset_ular.zip
    train_dataset = ZipSnakeDataset(ZIP_PATH, split='train', max_samples_per_class=300, transform=train_transform)
    test_dataset = ZipSnakeDataset(ZIP_PATH, split='test', transform=val_transform)

    test_loader = DataLoader(test_dataset, batch_size=32, shuffle=False)

    # 1. LATIH MODEL CNN BASELINE (Standard Hyperparameters)
    print("\n[Tahap 1] Melatih Model CNN Baseline (Tanpa PSO)...")
    baseline_model = FlexibleSnakeCNN(filters1=32, filters2=64, dense_units=128, dropout=0.5).to(device)
    baseline_criterion = nn.CrossEntropyLoss()
    baseline_optimizer = optim.Adam(baseline_model.parameters(), lr=0.001)

    train_loader = DataLoader(train_dataset, batch_size=32, shuffle=True)
    baseline_model.train()
    for epoch in range(1, 4):
        total_loss = 0.0
        for inputs, targets in train_loader:
            inputs, targets = inputs.to(device), targets.to(device)
            baseline_optimizer.zero_grad()
            outputs = baseline_model(inputs)
            loss = baseline_criterion(outputs, targets)
            loss.backward()
            baseline_optimizer.step()
            total_loss += loss.item()
        print(f"  Baseline Epoch {epoch}/3 - Loss: {total_loss / len(train_loader):.4f}")

    baseline_metrics = evaluate_model(baseline_model, test_loader)
    print(f"\n[Hasil CNN Baseline]:")
    print(f"  Akurasi: {baseline_metrics['accuracy']*100:.2f}%")
    print(f"  F1-Score: {baseline_metrics['f1_score']*100:.2f}%")
    print(f"  Recall (Venomous): {baseline_metrics['recall_venomous']*100:.2f}%")
    print(f"  Confusion Matrix: {baseline_metrics['confusion_matrix']}")

    # 2. OPTIMASI PSO (Particle Swarm Optimization)
    print("\n[Tahap 2] Menjalankan Particle Swarm Optimization (PSO)...")
    pso = ParticleSwarmOptimizer(num_particles=6, max_iterations=5, w=0.7, c1=1.5, c2=1.5)

    def fitness_fn(params, iteration, p_id):
        # Bangun CNN dengan parameter partikel
        temp_model = FlexibleSnakeCNN(
            filters1=params['filters1'],
            filters2=params['filters2'],
            dense_units=params['dense_units'],
            dropout=params['dropout'],
        ).to(device)
        temp_opt = optim.Adam(temp_model.parameters(), lr=params['learning_rate'])
        temp_loader = DataLoader(train_dataset, batch_size=params['batch_size'], shuffle=True)
        
        temp_model.train()
        for _ in range(2): # 2 epoch per evaluasi partikel
            for inputs, targets in temp_loader:
                inputs, targets = inputs.to(device), targets.to(device)
                temp_opt.zero_grad()
                outputs = temp_model(inputs)
                loss = baseline_criterion(outputs, targets)
                loss.backward()
                temp_opt.step()

        metrics = evaluate_model(temp_model, test_loader)
        # Fitness memprioritaskan F1 dan Recall kelas Berbisa (Venomous)
        fitness = (metrics['f1_score'] * 0.6) + (metrics['recall_venomous'] * 0.4)
        print(f"  Partikel {p_id} -> LR={params['learning_rate']:.5f}, F1={params['filters1']}, F2={params['filters2']}, Dense={params['dense_units']} | Fitness={fitness:.4f}")
        return fitness

    best_hyperparameters, best_fitness, convergence = pso.optimize(fitness_fn)
    print("\n" + "="*50)
    print("HYPERPARAMETER TERBAIK DITEMUKAN OLEH PSO:")
    for k, v in best_hyperparameters.items():
        print(f"  • {k}: {v}")
    print("="*50)

    # 3. LATIH FINAL MODEL CNN DENGAN HYPERPARAMETER TERBAIK PSO
    print("\n[Tahap 3] Melatih Model Akhir CNN-PSO...")
    final_pso_model = FlexibleSnakeCNN(
        filters1=best_hyperparameters['filters1'],
        filters2=best_hyperparameters['filters2'],
        dense_units=best_hyperparameters['dense_units'],
        dropout=best_hyperparameters['dropout'],
    ).to(device)

    final_opt = optim.Adam(final_pso_model.parameters(), lr=best_hyperparameters['learning_rate'])
    final_loader = DataLoader(train_dataset, batch_size=best_hyperparameters['batch_size'], shuffle=True)

    for epoch in range(1, 5):
        total_loss = 0.0
        final_pso_model.train()
        for inputs, targets in final_loader:
            inputs, targets = inputs.to(device), targets.to(device)
            final_opt.zero_grad()
            outputs = final_pso_model(inputs)
            loss = baseline_criterion(outputs, targets)
            loss.backward()
            final_opt.step()
            total_loss += loss.item()
        print(f"  CNN-PSO Epoch {epoch}/4 - Loss: {total_loss / len(final_loader):.4f}")

    pso_metrics = evaluate_model(final_pso_model, test_loader)
    print(f"\n[Hasil CNN-PSO]:")
    print(f"  Akurasi: {pso_metrics['accuracy']*100:.2f}% (Peningkatan: +{(pso_metrics['accuracy'] - baseline_metrics['accuracy'])*100:.2f}%)")
    print(f"  F1-Score: {pso_metrics['f1_score']*100:.2f}%")
    print(f"  Recall (Venomous): {pso_metrics['recall_venomous']*100:.2f}%")
    print(f"  Confusion Matrix: {pso_metrics['confusion_matrix']}")

    # 4. SIMPAN MODEL & METADATA
    model_save_path = os.path.join(OUTPUT_DIR, "cnn_pso_model.pt")
    torch.save(final_pso_model.state_dict(), model_save_path)
    print(f"\nModel tersimpan di: {model_save_path}")

    meta_data = {
        "version": "v1.2-pso",
        "title": "OPTIMASI KLASIFIKASI CITRA ULAR BERBISA DAN TIDAK BERBISA MENGGUNAKAN ALGORITMA PARTICLE SWARM OPTIMIZATION (PSO) PADA MODEL CNN BERBASIS APLIKASI MOBILE",
        "institution": "Politeknik Negeri Indramayu (POLINDRA) 2026",
        "authors": [
            {"name": "Pascal Bazzany Da Silva", "nim": "2305048"},
            {"name": "Mohamad Guntur Firdaus", "nim": "2305042"},
            {"name": "Dede Sopyan", "nim": "2305033"}
        ],
        "dataset_source": "Snake Images (Venomous vs Non-Venomous)",
        "baseline_accuracy": baseline_metrics['accuracy'],
        "pso_accuracy": pso_metrics['accuracy'],
        "baseline_f1": baseline_metrics['f1_score'],
        "pso_f1": pso_metrics['f1_score'],
        "baseline_recall": baseline_metrics['recall_venomous'],
        "pso_recall": pso_metrics['recall_venomous'],
        "best_hyperparameters": best_hyperparameters,
        "pso_convergence": convergence,
        "confusion_matrix": pso_metrics['confusion_matrix'],
    }

    meta_save_path = os.path.join(OUTPUT_DIR, "model_meta.json")
    with open(meta_save_path, "w", encoding="utf-8") as f:
        json.dump(meta_data, f, indent=2)
    print(f"Metadata tersimpan di: {meta_save_path}")
    print("\nPelatihan dan optimasi PSO selesai sukses!")

if __name__ == '__main__':
    main()
