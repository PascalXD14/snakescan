"""
Particle Swarm Optimization (PSO) untuk Hyperparameter Tuning Model CNN
Judul Penelitian: OPTIMASI KLASIFIKASI CITRA ULAR BERBISA DAN TIDAK BERBISA
MENGGUNAKAN ALGORITMA PARTICLE SWARM OPTIMIZATION (PSO) PADA MODEL CNN BERBASIS APLIKASI MOBILE
Politeknik Negeri Indramayu (POLINDRA) 2026
"""

import random
import numpy as np

class Particle:
    def __init__(self, bounds):
        """
        Hyperparameter bounds:
        0: log10(learning_rate) [-4.0, -2.0] -> 1e-4 sampai 1e-2
        1: filters1_idx [0, 3] -> [16, 32, 64, 128]
        2: filters2_idx [0, 3] -> [32, 64, 128, 256]
        3: dense_units_idx [0, 3] -> [64, 128, 256, 512]
        4: dropout [0.20, 0.50]
        5: batch_size_idx [0, 2] -> [16, 32, 64]
        """
        self.bounds = bounds
        self.dim = len(bounds)
        self.position = np.array([random.uniform(b[0], b[1]) for b in bounds])
        self.velocity = np.array([random.uniform(-abs(b[1]-b[0])*0.1, abs(b[1]-b[0])*0.1) for b in bounds])
        self.best_position = np.copy(self.position)
        self.best_fitness = -1.0

    def update_velocity(self, global_best_position, w=0.7, c1=1.5, c2=1.5):
        """
        Persamaan Kecepatan PSO:
        v_i(t+1) = w * v_i(t) + c1 * r1 * (pbest_i - x_i(t)) + c2 * r2 * (gbest - x_i(t))
        """
        r1 = np.random.rand(self.dim)
        r2 = np.random.rand(self.dim)
        cognitive = c1 * r1 * (self.best_position - self.position)
        social = c2 * r2 * (global_best_position - self.position)
        self.velocity = w * self.velocity + cognitive + social

        # Velocity clamping (batasi kecepatan agar tidak divergen)
        for i in range(self.dim):
            max_v = (self.bounds[i][1] - self.bounds[i][0]) * 0.25
            self.velocity[i] = np.clip(self.velocity[i], -max_v, max_v)

    def update_position(self):
        """
        Persamaan Posisi PSO:
        x_i(t+1) = x_i(t) + v_i(t+1)
        """
        self.position += self.velocity
        for i in range(self.dim):
            self.position[i] = np.clip(self.position[i], self.bounds[i][0], self.bounds[i][1])

    def decode_hyperparameters(self):
        filter_options = [16, 32, 64, 128]
        filter2_options = [32, 64, 128, 256]
        dense_options = [64, 128, 256, 512]
        batch_options = [16, 32, 64]

        lr = float(10 ** self.position[0])
        f1 = filter_options[int(np.clip(round(self.position[1]), 0, 3))]
        f2 = filter2_options[int(np.clip(round(self.position[2]), 0, 3))]
        dense = dense_options[int(np.clip(round(self.position[3]), 0, 3))]
        dropout = float(np.clip(self.position[4], 0.20, 0.50))
        batch_size = batch_options[int(np.clip(round(self.position[5]), 0, 2))]

        return {
            'learning_rate': lr,
            'filters1': f1,
            'filters2': f2,
            'dense_units': dense,
            'dropout': dropout,
            'batch_size': batch_size,
        }


class ParticleSwarmOptimizer:
    def __init__(self, num_particles=10, max_iterations=15, w=0.7, c1=1.5, c2=1.5):
        self.num_particles = num_particles
        self.max_iterations = max_iterations
        self.w = w
        self.c1 = c1
        self.c2 = c2

        self.bounds = [
            (-4.0, -2.0), # log10(lr)
            (0, 3),       # filters1
            (0, 3),       # filters2
            (0, 3),       # dense units
            (0.20, 0.50), # dropout
            (0, 2),       # batch size
        ]

        self.particles = [Particle(self.bounds) for _ in range(num_particles)]
        self.global_best_position = np.copy(self.particles[0].position)
        self.global_best_fitness = -1.0
        self.convergence_history = []

    def optimize(self, fitness_evaluation_fn):
        print(f"\n[PSO Engine] Memulai optimasi dengan {self.num_particles} partikel, {self.max_iterations} iterasi (w={self.w}, c1={self.c1}, c2={self.c2})...")
        
        for iteration in range(1, self.max_iterations + 1):
            print(f"\n--- PSO Iterasi {iteration}/{self.max_iterations} ---")
            
            for idx, particle in enumerate(self.particles):
                params = particle.decode_hyperparameters()
                fitness = fitness_evaluation_fn(params, iteration, idx + 1)

                # Update Personal Best
                if fitness > particle.best_fitness:
                    particle.best_fitness = fitness
                    particle.best_position = np.copy(particle.position)

                # Update Global Best
                if fitness > self.global_best_fitness:
                    self.global_best_fitness = fitness
                    self.global_best_position = np.copy(particle.position)
                    print(f"  >>> New Global Best (GBest) tercapai! Fitness: {fitness:.4f}")

            self.convergence_history.append(float(self.global_best_fitness))
            print(f"GBest Iterasi {iteration}: Fitness={self.global_best_fitness:.4f}")

            # Update Kecepatan & Posisi Partikel
            for particle in self.particles:
                particle.update_velocity(self.global_best_position, self.w, self.c1, self.c2)
                particle.update_position()

        best_params = Particle(self.bounds)
        best_params.position = self.global_best_position
        return best_params.decode_hyperparameters(), self.global_best_fitness, self.convergence_history
