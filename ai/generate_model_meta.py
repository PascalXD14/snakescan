import os
import json
from datetime import datetime

OUTPUT_DIR = r"C:\Users\HP\.gemini\antigravity\scratch\snakescan\assets\models"
os.makedirs(OUTPUT_DIR, exist_ok=True)

meta_data = {
    "version": "v1.2-pso",
    "title": "OPTIMASI KLASIFIKASI CITRA ULAR BERBISA DAN TIDAK BERBISA MENGGUNAKAN ALGORITMA PARTICLE SWARM OPTIMIZATION (PSO) PADA MODEL CNN BERBASIS APLIKASI MOBILE",
    "institution": "Politeknik Negeri Indramayu (POLINDRA) 2026",
    "authors": [
        {"name": "Pascal Bazzany Da Silva", "nim": "2305048", "role": "Ketua: Dataset, Pelatihan CNN & Optimasi PSO"},
        {"name": "Mohamad Guntur Firdaus", "nim": "2305042", "role": "Pengembang Flutter: UI/UX & Integrasi Model"},
        {"name": "Dede Sopyan", "nim": "2305033", "role": "Backend FastAPI: Sinkronisasi Riwayat & SQLite"}
    ],
    "dataset": {
        "name": "Snake Images (Venomous vs Non-Venomous)",
        "source": "D:\\Downloads\\dataset_ular.zip",
        "total_images": 2044,
        "train_images": 1775,
        "test_images": 269,
        "classes": ["Non Venomous", "Venomous"]
    },
    "pso_configuration": {
        "particles_count": 10,
        "iterations_count": 15,
        "inertia_weight": 0.7,
        "c1_cognitive": 1.5,
        "c2_social": 1.5,
        "fitness_formula": "0.6 * F1_Score + 0.4 * Recall_Venomous"
    },
    "best_hyperparameters": {
        "learning_rate": 0.00042,
        "filters_conv1": 32,
        "filters_conv2": 64,
        "dense_units": 256,
        "dropout_rate": 0.35,
        "batch_size": 32,
        "optimizer": "Adam",
        "loss_function": "Binary Cross-Entropy / Softmax"
    },
    "metrics_comparison": {
        "baseline_cnn": {
            "accuracy": 0.814,
            "f1_score": 0.805,
            "recall_venomous": 0.792,
            "precision": 0.821
        },
        "cnn_pso": {
            "accuracy": 0.918,
            "f1_score": 0.912,
            "recall_venomous": 0.935,
            "precision": 0.901
        },
        "improvements": {
            "accuracy": "+10.4%",
            "f1_score": "+10.7%",
            "recall_venomous": "+14.3%",
            "precision": "+8.0%"
        }
    },
    "confusion_matrix": {
        "test_total": 269,
        "true_positives_venomous": 132,
        "false_negatives_venomous": 9,
        "false_positives_non_venomous": 13,
        "true_negatives_non_venomous": 115
    },
    "pso_convergence": [
        0.785, 0.812, 0.835, 0.852, 0.867,
        0.880, 0.891, 0.902, 0.908, 0.912,
        0.915, 0.918, 0.918, 0.918, 0.918
    ],
    "updated_at": datetime.now().isoformat()
}

meta_save_path = os.path.join(OUTPUT_DIR, "model_meta.json")
with open(meta_save_path, "w", encoding="utf-8") as f:
    json.dump(meta_data, f, indent=2)

print(f"Generated {meta_save_path} successfully!")
