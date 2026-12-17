# Skema database MySQL siap impor ke phpMyAdmin / MySQL Hosting
CREATE TABLE IF NOT EXISTS server_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NULL,
    image_path TEXT NOT NULL,
    label VARCHAR(100) NOT NULL,
    confidence DOUBLE NOT NULL,
    model_version VARCHAR(100) NOT NULL,
    created_at VARCHAR(64) NOT NULL,
    synced_at VARCHAR(64) NOT NULL,
    notes TEXT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS server_snake_info (
    id INT PRIMARY KEY,
    nama_umum VARCHAR(200) NOT NULL,
    nama_ilmiah VARCHAR(200) NULL,
    kategori VARCHAR(100) NOT NULL,
    tingkat_bahaya VARCHAR(150) NULL,
    jenis_bisa VARCHAR(200) NULL,
    ciri_visual TEXT NOT NULL,
    habitat TEXT NULL,
    penanganan_pertama TEXT NOT NULL,
    image_asset VARCHAR(255) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO server_snake_info (
    id, nama_umum, nama_ilmiah, kategori, tingkat_bahaya,
    jenis_bisa, ciri_visual, habitat, penanganan_pertama, image_asset
) VALUES
(1, 'Kobra Jawa / Sendok Jawa', 'Naja sputatrix', 'Berbisa', 'Sangat Tinggi', 'Neurotoksik & Sitotoksik (Dapat Menyembur)', 'Dapat menegakkan tubuh dan melebarkan leher menyerupai sendok, pupil bulat, mampu menyemburkan bisa hingga 2 meter.', 'Perkebunan, sawah, tumpukan kayu, selokan, dan sekitar pemukiman warga.', 'Jauhkan diri, bilas mata jika terkena semburan 15-20 menit, lakukan imobilisasi total jika tergigit, segera ke IGD untuk SABU.', 'assets/images/sample_venomous_6.jpg'),
(2, 'Ular Bangkai Laut / Viper Hijau', 'Trimeresurus albolabris', 'Berbisa', 'Tinggi', 'Hemotoksik (Merusak Pembekuan Darah & Jaringan)', 'Kepala segitiga tegas, leher ramping, tubuh hijau cerah dengan ekor kemerahan, pupil elips vertikal, memiliki sensor panas.', 'Ranting semak-semak, pepohonan rendah, kebun teh/kopi, dan tanaman bambu.', 'Tenangkan korban, imobilisasi tungkai dengan bidai, lepas perhiasan ketat, segera rujuk ke rumah sakit untuk SABU.', 'assets/images/sample_venomous_7.jpg'),
(3, 'Ular Weling', 'Bungarus candidus', 'Berbisa', 'Sangat Tinggi (Mematikan)', 'Neurotoksik Kuat (Melumpuhkan Sistem Pernapasan)', 'Pola belang hitam-putih melingkar di punggung, bagian bawah perut putih polos, penampang tubuh segitiga tumpul, ekor meruncing.', 'Dataran rendah, dekat perairan, sawah, rawa, dan sering masuk rumah pada malam hari.', 'Imobilisasi total, korban berbaring tanpa bergerak, pantau pernapasan, segera bawa ke IGD RSUD.', 'assets/images/sample_venomous_8.jpg'),
(4, 'Ular Welang', 'Bungarus fasciatus', 'Berbisa', 'Sangat Tinggi', 'Neurotoksik Kuat', 'Belang kuning-hitam lebar melingkari seluruh tubuh hingga perut, ujung ekor tumpul membundar.', 'Hutan primer/sekunder, tepi sungai, persawahan, dan perkebunan.', 'Balut imobilisasi seperti penanganan patah tulang, jangan buat sayatan/tourniquet, segera ke rumah sakit.', 'assets/images/sample_venomous_9.jpg'),
(5, 'Ular Sanca Kembang / Reticulated Python', 'Malayopython reticulatus', 'Tidak Berbisa', 'Menengah (Kekuatan Lilitan & Gigi Tajam)', 'Tidak Berbisa (Bukan Bisa Beracun)', 'Pola jaring geometris warna kuning keemasan, hitam, dan cokelat; tubuh besar memanjang; pupil elips vertikal.', 'Hutan hujan tropis, rawa-rawa, saluran air perkotaan, dan gorong-gorong.', 'Cuci luka robek gigitan dengan air mengalir & sabun antiseptik 10 menit, periksakan ke puskesmas/dokter untuk profilaksis tetanus.', 'assets/images/sample_non_venomous_0.jpg'),
(6, 'Ular Jali / Koros (Rat Snake)', 'Ptyas mucosa / Ptyas korros', 'Tidak Berbisa', 'Rendah (Sahabat Petani / Pembasmi Tikus)', 'Tidak Berbisa', 'Tubuh ramping gesit, warna cokelat zaitun/abu-abu dengan garis hitam tipis di bibir dan leher bawah, mata besar pupil bulat.', 'Persawahan, semak belukar terbuka, ladang jagung, dan kebun sayur.', 'Cuci luka gigitan dengan air bersih mengalir & sabun, oleskan antiseptik luar. Tidak memerlukan SABU.', 'assets/images/sample_non_venomous_1.jpg'),
(7, 'Ular Pucuk / Ular Daun', 'Ahaetulla prasina', 'Tidak Berbisa', 'Rendah (Bisa Lemah / Tidak Berbahaya bagi Manusia)', 'Bisa Lemah Rear-Fanged (Hanya untuk Mangsa Kecil)', 'Moncong kepala sangat lancip menyerupai ujung daun, tubuh sangat langsing hijau terang, pupil horizontal.', 'Pepohonan rindang, tanaman hias pekarangan, dan ranting perdu di kebun.', 'Bersihkan dengan air sabun dan oleskan antiseptik ringan.', 'assets/images/sample_non_venomous_2.jpg'),
(8, 'Ular Pipa / Ular Kepala Dua', 'Cylindrophis ruffus', 'Tidak Berbisa', 'Rendah (Sangat Jinak)', 'Tidak Berbisa', 'Tubuh silindris gemuk bersisik licin hitam/cokelat tua, bagian bawah ekor merah mencolok sebagai kamuflase.', 'Tanah gembur berlumpur, pematang sawah, dan bawah tumpukan daun membusuk.', 'Jika tergores, cukup cuci bersih dengan air sabun dan antiseptik biasa.', 'assets/images/sample_non_venomous_3.jpg');
