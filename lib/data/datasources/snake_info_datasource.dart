import '../models/snake_info_model.dart';

class SnakeInfoDataSource {
  static final List<SnakeInfoModel> defaultSnakes = [
    const SnakeInfoModel(
      id: 1,
      commonName: 'Kobra Jawa / Sendok Jawa',
      scientificName: 'Naja sputatrix',
      category: 'Berbisa',
      dangerLevel: 'Sangat Tinggi',
      venomType: 'Neurotoksik & Sitotoksik (Dapat Menyembur)',
      visualFeatures:
          'Dapat menegakkan tubuh dan melebarkan leher (rusuk memipih menyerupai sendok), warna tubuh abu-abu kehitaman atau cokelat pekat, pupil bulat, mata besar. Mampu menyemburkan bisa hingga jarak 2 meter langsung ke arah mata ancaman.',
      habitat: 'Perkebunan, sawah, tumpukan kayu, selokan, dan sekitar pemukiman warga.',
      firstAid:
          '1. Jauhkan diri dari ular (jangan mendekat).\n2. Jika bisa mengenai mata, segera bilas dengan air mengalir selama 15-20 menit.\n3. Jika digigit, lakukan IMOBILISASI TOTAL (pasang bidai atau perban elastis pada bagian yang digigit agar tidak bergerak sama sekali).\n4. JANGAN menghisap luka, JANGAN menyayat luka, JANGAN mengikat kencang tourniquet.\n5. Segera evakuasi ke IGD rumah sakit terdekat untuk penanganan Serum Anti Bisa Ular (SABU).',
      imageAsset: 'assets/images/sample_venomous_6.jpg',
    ),
    const SnakeInfoModel(
      id: 2,
      commonName: 'Ular Bangkai Laut / Viper Hijau',
      scientificName: 'Trimeresurus albolabris',
      category: 'Berbisa',
      dangerLevel: 'Tinggi',
      venomType: 'Hemotoksik (Merusak Pembekuan Darah & Jaringan)',
      visualFeatures:
          'Kepala berbentuk segitiga jelas menyerupai anak panah, leher ramping, warna tubuh hijau cerah dengan ujung ekor kemerahan atau cokelat kemerahan (seperti terbakar), pupil mata vertikal (seperti celah kucing), memiliki lubang sensor panas (loreal pit) di antara mata dan hidung.',
      habitat: 'Ranting semak-semak, pepohonan rendah, kebun teh/kopi, dan tanaman bambu.',
      firstAid:
          '1. Pasien harus tenang dan istirahat total (detak jantung lambat menghambat penyebaran bisa).\n2. Imobilisasi tungkai dengan bidai atau penyangga kayu yang dibalut kain mitela/perban elastis.\n3. Lepaskan semua perhiasan, jam tangan, atau pakaian ketat sebelum terjadi pembengkakan hebat.\n4. Bawa segera ke fasilitas kesehatan rujukan yang memiliki fasilitas transfusi dan SABU.\n5. Dilarang keras mengompres es batu atau memberi jamu obat alternatif.',
      imageAsset: 'assets/images/sample_venomous_7.jpg',
    ),
    const SnakeInfoModel(
      id: 3,
      commonName: 'Ular Weling',
      scientificName: 'Bungarus candidus',
      category: 'Berbisa',
      dangerLevel: 'Sangat Tinggi (Mematikan)',
      venomType: 'Neurotoksik Kuat (Melumpuhkan Sistem Pernapasan)',
      visualFeatures:
          'Pola belang hitam-putih melingkar di seluruh tubuh bagian atas, namun bagian bawah perut berwarna putih polos. Penampang tubuh berbentuk segitiga tumpul dengan deretan sisik punggung membesar di bagian tengah, kepala oval membulat tanpa leher jelas, ekor meruncing runcing.',
      habitat: 'Dataran rendah, dekat perairan, sawah, rawa, dan sering masuk ke dalam rumah pada malam hari (nokturnal).',
      firstAid:
          '1. Imobilisasi total menggunakan teknik Pressure Immobilization Technique (balut rapat anggota gerak dari ujung jari hingga pangkal).\n2. Korban harus berbaring telentang tanpa bergerak.\n3. Perhatikan pernapasan pasien; bisa weling melumpuhkan otot pernapasan dalam beberapa jam tanpa rasa sakit berlebih di luka gigitan.\n4. Siapkan resusitasi atau bantuan napas buatan darurat jika korban mulai mengalami sesak napas/kelumpuhan kelopak mata (ptosis).\n5. Larikan secepatnya ke IGD RSUD.',
      imageAsset: 'assets/images/sample_venomous_8.jpg',
    ),
    const SnakeInfoModel(
      id: 4,
      commonName: 'Ular Welang',
      scientificName: 'Bungarus fasciatus',
      category: 'Berbisa',
      dangerLevel: 'Sangat Tinggi',
      venomType: 'Neurotoksik Kuat',
      visualFeatures:
          'Belang kuning-hitam atau putih-hitam lebar yang melingkari tubuh hingga ke bagian perut bawah. Ujung ekor tumpul membundar (tidak meruncing seperti weling), penampang punggung membentuk bubungan segitiga tajam menyerupai atap rumah.',
      habitat: 'Hutan primer/sekunder, tepi sungai, persawahan dan perkebunan karet/kelapa sawit.',
      firstAid:
          '1. Balut imobilisasi seperti penanganan patah tulang.\n2. Jangan buat sayatan atau ikatan mati tourniquet pada anggota badan.\n3. Tetap tenang, hindari pergerakan otot.\n4. Segera antar ke rumah sakit untuk pemantauan fungsi paru dan pemberian antivenom.',
      imageAsset: 'assets/images/sample_venomous_9.jpg',
    ),
    const SnakeInfoModel(
      id: 5,
      commonName: 'Ular Sanca Kembang / Reticulated Python',
      scientificName: 'Malayopython reticulatus',
      category: 'Tidak Berbisa',
      dangerLevel: 'Menengah (Kekuatan Lilitan & Gigi Tajam)',
      venomType: 'Tidak Berbisa (Bukan Bisa Beracun)',
      visualFeatures:
          'Ukuran tubuh besar dan panjang, pola jaring geometris berpola rumit warna kuning keemasan, hitam, dan putih kecokelatan di sepanjang punggung. Memiliki lubang sensor panas (labial pits) di bibir atas, pupil elips vertikal, sisik mengkilap saat terkena sinar matahari.',
      habitat: 'Hutan hujan tropis, rawa-rawa, saluran air perkotaan, dan gorong-gorong.',
      firstAid:
          '1. Meskipun tidak berbisa, gigitan ular piton meninggalkan luka robek infeksius karena deretan gigi tajam melengkung ke belakang.\n2. Bersihkan luka dengan air mengalir dan sabun antiseptik selama 10 menit.\n3. Berikan cairan antiseptik (povidone iodine) dan tutup dengan kassa steril.\n4. Periksakan ke dokter/puskesmas untuk mendapatkan suntikan profilaksis Tetanus (Anti-Tetanus Serum / Vaksin TT) dan antibiotik.',
      imageAsset: 'assets/images/sample_non_venomous_0.jpg',
    ),
    const SnakeInfoModel(
      id: 6,
      commonName: 'Ular Jali / Koros (Rat Snake)',
      scientificName: 'Ptyas mucosa / Ptyas korros',
      category: 'Tidak Berbisa',
      dangerLevel: 'Rendah (Sahabat Petani / Pembasmi Tikus)',
      venomType: 'Tidak Berbisa',
      visualFeatures:
          'Tubuh ramping dan sangat gesit, warna cokelat zaitun, abu-abu keperakan, atau tembaga dengan garis-garis hitam tipis di sela-sela sisik bibir dan leher bawah. Mata sangat besar dengan pupil bulat pekat.',
      habitat: 'Persawahan, semak belukar terbuka, ladang jagung, dan kebun sayur.',
      firstAid:
          '1. Cuci luka gigitan dengan air bersih mengalir dan sabun.\n2. Oleskan antiseptik luka luar.\n3. Tidak memerlukan Serum Anti Bisa Ular (SABU).\n4. Ular ini sangat bermanfaat bagi ekosistem pertanian karena memangsa hama tikus.',
      imageAsset: 'assets/images/sample_non_venomous_1.jpg',
    ),
    const SnakeInfoModel(
      id: 7,
      commonName: 'Ular Pucuk / Ular Daun',
      scientificName: 'Ahaetulla prasina',
      category: 'Tidak Berbisa',
      dangerLevel: 'Rendah (Bisa Lemah / Tidak Berbahaya bagi Manusia)',
      venomType: 'Bisa Lemah Rear-Fanged (Hanya Berefek pada Mangsa Kecil)',
      visualFeatures:
          'Moncong kepala sangat lancip dan memanjang menyerupai ujung daun bambu, tubuh sangat langsing seperti cambuk, warna hijau daun terang (kadang ada variasi abu-abu atau kuning), pupil mata horizontal memanjang (seperti lubang kunci).',
      habitat: 'Pepohonan rindang, tanaman hias pekarangan, ranting perdu di kebun.',
      firstAid:
          '1. Efek gigitan pada manusia paling parah hanya berupa gatal ringan atau bengkak lokal sesaat.\n2. Bersihkan dengan air sabun dan beri krim antihistamin atau antiseptik.\n3. Tidak berisiko fatal bagi keselamatan jiwa manusia.',
      imageAsset: 'assets/images/sample_non_venomous_2.jpg',
    ),
    const SnakeInfoModel(
      id: 8,
      commonName: 'Ular Pipa / Ular Kepala Dua',
      scientificName: 'Cylindrophis ruffus',
      category: 'Tidak Berbisa',
      dangerLevel: 'Rendah (Sangat Jinak)',
      venomType: 'Tidak Berbisa',
      visualFeatures:
          'Tubuh silindris gemuk dengan sisik sangat licin dan halus berkilau hitam atau cokelat tua keunguan. Bagian bawah ekor berwarna merah mencolok terang yang kerap ditegakkan seperti kepala cadangan ketika merasa terancam (kamuflase pertahanan). Kepala menyatu tanpa leher.',
      habitat: 'Tanah gembur berlumpur, pematang sawah, dan bawah tumpukan daun membusuk.',
      firstAid:
          '1. Sangat jarang menggigit manusia.\n2. Jika tergores giginya, cukup cuci bersih dengan air sabun dan antiseptik luka biasa.',
      imageAsset: 'assets/images/sample_non_venomous_3.jpg',
    ),
  ];
}
