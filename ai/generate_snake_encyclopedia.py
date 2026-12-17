import json
import os

data_dir = r"C:\Users\HP\.gemini\antigravity\scratch\snakescan\assets\data"
os.makedirs(data_dir, exist_ok=True)

snakes = [
    {
        "id": 1,
        "nama_umum": "Kobra Jawa / Sendok Jawa",
        "nama_ilmiah": "Naja sputatrix",
        "kategori": "Berbisa",
        "tingkat_bahaya": "Sangat Tinggi",
        "jenis_bisa": "Neurotoksik & Sitotoksik (Dapat Menyembur)",
        "ciri_visual": "Leher memipih menyerupai sendok saat waspada, warna abu-abu kehitaman atau cokelat pekat, pupil bulat, mata besar. Mampu menyemburkan bisa hingga jarak 2 meter ke arah mata ancaman.",
        "habitat": "Perkebunan, sawah, tumpukan kayu, selokan, dan sekitar pemukiman warga.",
        "penanganan_pertama": "1. Jauhkan diri dari ular.\n2. Jika terkena semburan pada mata, bilas air mengalir 15-20 menit.\n3. Jika digigit, IMOBILISASI TOTAL tungkai dengan bidai/spalk.\n4. Dilarang hisap/sayat luka atau ikat tourniquet ketat!\n5. Segera evakuasi ke IGD rumah sakit untuk Serum Anti Bisa Ular (SABU).",
        "image_asset": "assets/images/sample_venomous_6.jpg"
    },
    {
        "id": 2,
        "nama_umum": "Ular Bangkai Laut / Viper Hijau",
        "nama_ilmiah": "Trimeresurus albolabris",
        "kategori": "Berbisa",
        "tingkat_bahaya": "Tinggi",
        "jenis_bisa": "Hemotoksik (Merusak Pembekuan Darah & Jaringan)",
        "ciri_visual": "Kepala segitiga tegas menyerupai anak panah, leher ramping, warna tubuh hijau terang dengan ujung ekor kemerahan, pupil elips vertikal menyerupai mata kucing, memiliki lubang sensor panas (loreal pit).",
        "habitat": "Ranting semak-semak, pepohonan rendah, kebun teh/kopi, dan rumpun bambu.",
        "penanganan_pertama": "1. Korban harus tenang dan istirahat total.\n2. Imobilisasi tungkai dengan bidai kayu dan perban elastis.\n3. Lepaskan perhiasan dan jam tangan sebelum bengkak hebat.\n4. Segera bawa ke RSUD berfasilitas antivenom.",
        "image_asset": "assets/images/sample_venomous_7.jpg"
    },
    {
        "id": 3,
        "nama_umum": "Ular Weling",
        "nama_ilmiah": "Bungarus candidus",
        "kategori": "Berbisa",
        "tingkat_bahaya": "Sangat Tinggi (Mematikan)",
        "jenis_bisa": "Neurotoksik Kuat (Melumpuhkan Sistem Pernapasan)",
        "ciri_visual": "Pola belang hitam-putih melingkar di punggung, perut putih polos, penampang punggung membentuk bubungan segitiga tumpul, ekor meruncing lancip.",
        "habitat": "Dataran rendah, dekat parit, sawah, rawa, dan sering masuk rumah pada malam hari.",
        "penanganan_pertama": "1. Balut tekan imobilisasi total dari ujung jari hingga pangkal.\n2. Korban berbaring telentang tanpa bergerak.\n3. Pantau kelopak mata dan pernapasan secara ketat.\n4. Segera evakuasi ke IGD terdekat.",
        "image_asset": "assets/images/sample_venomous_8.jpg"
    },
    {
        "id": 4,
        "nama_umum": "Ular Welang",
        "nama_ilmiah": "Bungarus fasciatus",
        "kategori": "Berbisa",
        "tingkat_bahaya": "Sangat Tinggi",
        "jenis_bisa": "Neurotoksik Kuat",
        "ciri_visual": "Belang kuning-hitam atau putih-hitam lebar melingkari tubuh hingga ke bagian bawah perut, penampang punggung menyerupai atap rumah, ujung ekor tumpul membundar.",
        "habitat": "Hutan, semak lembap, tepian sungai, perkebunan kelapa sawit.",
        "penanganan_pertama": "1. Pasang bidai imobilisasi.\n2. Hindari gerakan aktif korban.\n3. Rujuk secepatnya ke rumah sakit rujukan antivenom.",
        "image_asset": "assets/images/sample_venomous_9.jpg"
    },
    {
        "id": 5,
        "nama_umum": "Ular Sanca Kembang / Reticulated Python",
        "nama_ilmiah": "Malayopython reticulatus",
        "kategori": "Tidak Berbisa",
        "tingkat_bahaya": "Menengah (Lilitan Kuat)",
        "jenis_bisa": "Tidak Berbisa",
        "ciri_visual": "Tubuh besar dan panjang, pola jaring geometris warna kuning emas, cokelat, dan hitam mengkilap, pupil elips vertikal, sensor panas di bibir atas.",
        "habitat": "Hutan tropis, rawa, saluran air perkotaan, dan gorong-gorong.",
        "penanganan_pertama": "1. Cuci luka gigitan dengan air mengalir dan sabun antiseptik 10 menit.\n2. Beri obat antiseptik luka luar.\n3. Periksakan ke dokter untuk suntik profilaksis Tetanus.",
        "image_asset": "assets/images/sample_non_venomous_0.jpg"
    },
    {
        "id": 6,
        "nama_umum": "Ular Jali / Koros (Rat Snake)",
        "nama_ilmiah": "Ptyas mucosa / Ptyas korros",
        "kategori": "Tidak Berbisa",
        "tingkat_bahaya": "Rendah (Pembasmi Hama Tikus)",
        "jenis_bisa": "Tidak Berbisa",
        "ciri_visual": "Tubuh ramping dan sangat cepat, warna cokelat zaitun atau tembaga dengan garis-garis tipis di sisik bibir, mata besar dengan pupil bulat pekat.",
        "habitat": "Persawahan, semak terbuka, ladang tegalan, pekarangan rumah.",
        "penanganan_pertama": "1. Bersihkan luka dengan air mengalir dan sabun antiseptik.\n2. Cukup obati dengan antiseptik luka biasa.",
        "image_asset": "assets/images/sample_non_venomous_1.jpg"
    },
    {
        "id": 7,
        "nama_umum": "Ular Pucuk / Ular Daun",
        "nama_ilmiah": "Ahaetulla prasina",
        "kategori": "Tidak Berbisa",
        "tingkat_bahaya": "Rendah (Bisa Lemah / Tidak Berbahaya)",
        "jenis_bisa": "Bisa Lemah Rear-Fanged (Hanya Efektif pada Kadal/Katak)",
        "ciri_visual": "Moncong sangat runcing pipih seperti daun bambu, tubuh sangat ramping seperti cambuk hijau cerah, pupil mata horizontal memanjang.",
        "habitat": "Pepohonan perdu, pagar tanaman pekarangan rumah.",
        "penanganan_pertama": "1. Bersihkan luka dengan sabun antiseptik.\n2. Gigitan tidak berbahaya bagi manusia (hanya gatal/bengkak sesaat).",
        "image_asset": "assets/images/sample_non_venomous_2.jpg"
    },
    {
        "id": 8,
        "nama_umum": "Ular Pipa / Ular Kepala Dua",
        "nama_ilmiah": "Cylindrophis ruffus",
        "kategori": "Tidak Berbisa",
        "tingkat_bahaya": "Rendah (Jinak)",
        "jenis_bisa": "Tidak Berbisa",
        "ciri_visual": "Tubuh silindris gemuk dengan sisik halus mengkilap kehitaman, ujung bawah ekor merah cerah yang ditegakkan seperti kepala cadangan saat terancam.",
        "habitat": "Tanah gembur berlumpur, pematang sawah, serasah daun basah.",
        "penanganan_pertama": "1. Cuci luka bila tergores.\n2. Ular sangat jinak dan tidak menggigit.",
        "image_asset": "assets/images/sample_non_venomous_3.jpg"
    }
]

out_path = os.path.join(data_dir, "snake_encyclopedia.json")
with open(out_path, "w", encoding="utf-8") as f:
    json.dump(snakes, f, indent=2)

print(f"Generated {out_path} with {len(snakes)} entries.")
