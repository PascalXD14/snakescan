<?php
/**
 * SnakeScan REST API (PHP + PDO MySQL) untuk Shared Hosting
 * Mendukung endpoint:
 *   GET  /health
 *   GET  /model/latest
 *   GET  /history
 *   POST /history/sync
 *   GET  /snake-info
 *   POST /predict
 */

declare(strict_types=1);

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Accept, Authorization');
header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once __DIR__ . '/config.php';

function respond(int $status, array $payload): void
{
    http_response_code($status);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function getPdo(): PDO
{
    $dsn = sprintf(
        'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
        DB_HOST,
        DB_PORT,
        DB_NAME
    );

    return new PDO($dsn, DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
}

function ensureSchema(PDO $pdo): void
{
    $pdo->exec("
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
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ");

    $pdo->exec("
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
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ");

    $count = (int)$pdo->query("SELECT COUNT(*) FROM server_snake_info")->fetchColumn();
    if ($count === 0) {
        $seed = [
            [1, 'Kobra Jawa / Sendok Jawa', 'Naja sputatrix', 'Berbisa', 'Sangat Tinggi', 'Neurotoksik & Sitotoksik (Dapat Menyembur)', 'Dapat menegakkan tubuh dan melebarkan leher menyerupai sendok, pupil bulat, mampu menyemburkan bisa hingga 2 meter.', 'Perkebunan, sawah, tumpukan kayu, selokan, dan sekitar pemukiman warga.', 'Jauhkan diri, bilas mata jika terkena semburan 15-20 menit, lakukan imobilisasi total jika tergigit, segera ke IGD untuk SABU.', 'assets/images/sample_venomous_6.jpg'],
            [2, 'Ular Bangkai Laut / Viper Hijau', 'Trimeresurus albolabris', 'Berbisa', 'Tinggi', 'Hemotoksik (Merusak Pembekuan Darah & Jaringan)', 'Kepala segitiga tegas, leher ramping, tubuh hijau cerah dengan ekor kemerahan, pupil elips vertikal, memiliki sensor panas.', 'Ranting semak-semak, pepohonan rendah, kebun teh/kopi, dan tanaman bambu.', 'Tenangkan korban, imobilisasi tungkai dengan bidai, lepas perhiasan ketat, segera rujuk ke rumah sakit untuk SABU.', 'assets/images/sample_venomous_7.jpg'],
            [3, 'Ular Weling', 'Bungarus candidus', 'Berbisa', 'Sangat Tinggi (Mematikan)', 'Neurotoksik Kuat (Melumpuhkan Sistem Pernapasan)', 'Pola belang hitam-putih melingkar di punggung, bagian bawah perut putih polos, penampang tubuh segitiga tumpul, ekor meruncing.', 'Dataran rendah, dekat perairan, sawah, rawa, dan sering masuk rumah pada malam hari.', 'Imobilisasi total, korban berbaring tanpa bergerak, pantau pernapasan, segera bawa ke IGD RSUD.', 'assets/images/sample_venomous_8.jpg'],
            [4, 'Ular Welang', 'Bungarus fasciatus', 'Berbisa', 'Sangat Tinggi', 'Neurotoksik Kuat', 'Belang kuning-hitam lebar melingkari seluruh tubuh hingga perut, ujung ekor tumpul membundar.', 'Hutan primer/sekunder, tepi sungai, persawahan, dan perkebunan.', 'Balut imobilisasi seperti penanganan patah tulang, jangan buat sayatan/tourniquet, segera ke rumah sakit.', 'assets/images/sample_venomous_9.jpg'],
            [5, 'Ular Sanca Kembang / Reticulated Python', 'Malayopython reticulatus', 'Tidak Berbisa', 'Menengah (Kekuatan Lilitan & Gigi Tajam)', 'Tidak Berbisa (Bukan Bisa Beracun)', 'Pola jaring geometris warna kuning keemasan, hitam, dan cokelat; tubuh besar memanjang; pupil elips vertikal.', 'Hutan hujan tropis, rawa-rawa, saluran air perkotaan, dan gorong-gorong.', 'Cuci luka robek gigitan dengan air mengalir & sabun antiseptik 10 menit, periksakan ke puskesmas/dokter untuk profilaksis tetanus.', 'assets/images/sample_non_venomous_0.jpg'],
            [6, 'Ular Jali / Koros (Rat Snake)', 'Ptyas mucosa / Ptyas korros', 'Tidak Berbisa', 'Rendah (Sahabat Petani / Pembasmi Tikus)', 'Tidak Berbisa', 'Tubuh ramping gesit, warna cokelat zaitun/abu-abu dengan garis hitam tipis di bibir dan leher bawah, mata besar pupil bulat.', 'Persawahan, semak belukar terbuka, ladang jagung, dan kebun sayur.', 'Cuci luka gigitan dengan air bersih mengalir & sabun, oleskan antiseptik luar. Tidak memerlukan SABU.', 'assets/images/sample_non_venomous_1.jpg'],
            [7, 'Ular Pucuk / Ular Daun', 'Ahaetulla prasina', 'Tidak Berbisa', 'Rendah (Bisa Lemah / Tidak Berbahaya bagi Manusia)', 'Bisa Lemah Rear-Fanged (Hanya untuk Mangsa Kecil)', 'Moncong kepala sangat lancip menyerupai ujung daun, tubuh sangat langsing hijau terang, pupil horizontal.', 'Pepohonan rindang, tanaman hias pekarangan, dan ranting perdu di kebun.', 'Bersihkan dengan air sabun dan oleskan antiseptik ringan.', 'assets/images/sample_non_venomous_2.jpg'],
            [8, 'Ular Pipa / Ular Kepala Dua', 'Cylindrophis ruffus', 'Tidak Berbisa', 'Rendah (Sangat Jinak)', 'Tidak Berbisa', 'Tubuh silindris gemuk bersisik licin hitam/cokelat tua, bagian bawah ekor merah mencolok sebagai kamuflase.', 'Tanah gembur berlumpur, pematang sawah, dan bawah tumpukan daun membusuk.', 'Jika tergores, cukup cuci bersih dengan air sabun dan antiseptik biasa.', 'assets/images/sample_non_venomous_3.jpg'],
        ];
        $stmt = $pdo->prepare("
            INSERT IGNORE INTO server_snake_info (
                id, nama_umum, nama_ilmiah, kategori, tingkat_bahaya,
                jenis_bisa, ciri_visual, habitat, penanganan_pertama, image_asset
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ");
        foreach ($seed as $row) {
            $stmt->execute($row);
        }
    }
}

function getRoute(): string
{
    if (!empty($_GET['route'])) {
        return '/' . trim((string)$_GET['route'], '/');
    }

    $uriPath = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
    $scriptDir = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '')), '/');
    if ($scriptDir !== '' && $scriptDir !== '/' && strpos($uriPath, $scriptDir) === 0) {
        $uriPath = substr($uriPath, strlen($scriptDir));
    }
    $scriptFile = '/' . basename(__FILE__);
    if (strpos($uriPath, $scriptFile) === 0) {
        $uriPath = substr($uriPath, strlen($scriptFile));
    }
    $route = '/' . trim((string)$uriPath, '/');
    return $route === '//' ? '/' : $route;
}

$method = $_SERVER['REQUEST_METHOD'];
$route = getRoute();

if ($method === 'GET' && ($route === '/' || $route === '/api.php')) {
    respond(200, [
        'status' => 'online',
        'app' => 'SnakeScan Backend API',
        'runtime' => 'PHP + MySQL (Shared Hosting)',
        'domain' => 'https://gntrfrds.web.id/ai',
        'endpoints' => ['/health', '/model/latest', '/history', '/history/sync', '/snake-info', '/predict'],
    ]);
}

if ($method === 'GET' && $route === '/health') {
    try {
        $pdo = getPdo();
        ensureSchema($pdo);
        $pdo->query('SELECT 1')->fetch();
        respond(200, [
            'status' => 'healthy',
            'database' => 'mysql',
            'timestamp' => date(DATE_ATOM),
        ]);
    } catch (Throwable $e) {
        respond(503, [
            'status' => 'error',
            'detail' => 'Koneksi MySQL gagal: ' . $e->getMessage(),
        ]);
    }
}

if ($method === 'GET' && $route === '/model/latest') {
    respond(200, [
        'version' => 'CNN-PSO 3-Kelas (MobileNetV2)',
        'classes' => ['Bukan Ular', 'Non Venomous', 'Venomous'],
        'venomous_threshold' => 0.50,
        'updated_at' => date(DATE_ATOM),
    ]);
}

if ($method === 'GET' && $route === '/history') {
    try {
        $pdo = getPdo();
        ensureSchema($pdo);
        $rows = $pdo->query('SELECT * FROM server_history ORDER BY id DESC')->fetchAll();
        foreach ($rows as &$r) {
            $r['id'] = (int)$r['id'];
            $r['client_id'] = $r['client_id'] !== null ? (int)$r['client_id'] : null;
            $r['confidence'] = (float)$r['confidence'];
        }
        respond(200, ['success' => true, 'count' => count($rows), 'data' => $rows]);
    } catch (Throwable $e) {
        respond(500, ['success' => false, 'detail' => $e->getMessage()]);
    }
}

if ($method === 'POST' && $route === '/history/sync') {
    $raw = file_get_contents('php://input');
    $body = json_decode($raw ?: '', true);
    if (!is_array($body) || !isset($body['items']) || !is_array($body['items'])) {
        respond(400, ['success' => false, 'detail' => 'Payload harus berisi array items.']);
    }

    try {
        $pdo = getPdo();
        ensureSchema($pdo);
        $pdo->beginTransaction();

        $stmt = $pdo->prepare("
            INSERT INTO server_history (
                client_id, image_path, label, confidence,
                model_version, created_at, synced_at, notes
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ");

        $nowStr = date(DATE_ATOM);
        $saved = 0;
        foreach ($body['items'] as $item) {
            if (!is_array($item)) {
                continue;
            }
            $stmt->execute([
                isset($item['id']) ? (int)$item['id'] : null,
                (string)($item['image_path'] ?? ''),
                (string)($item['label'] ?? 'Objek Bukan Ular'),
                (float)($item['confidence'] ?? 0.0),
                (string)($item['model_version'] ?? 'CNN-PSO 3-Kelas (MobileNetV2)'),
                (string)($item['created_at'] ?? $nowStr),
                $nowStr,
                isset($item['notes']) ? (string)$item['notes'] : null,
            ]);
            $saved++;
        }

        $pdo->commit();
        respond(200, ['success' => true, 'synced_count' => $saved, 'timestamp' => $nowStr]);
    } catch (Throwable $e) {
        if (isset($pdo) && $pdo->inTransaction()) {
            $pdo->rollBack();
        }
        respond(500, ['success' => false, 'detail' => 'Gagal menyimpan ke MySQL: ' . $e->getMessage()]);
    }
}

if ($method === 'GET' && $route === '/snake-info') {
    try {
        $pdo = getPdo();
        ensureSchema($pdo);
        $rows = $pdo->query('SELECT * FROM server_snake_info ORDER BY id ASC')->fetchAll();
        foreach ($rows as &$r) {
            $r['id'] = (int)$r['id'];
        }
        respond(200, ['success' => true, 'count' => count($rows), 'data' => $rows]);
    } catch (Throwable $e) {
        respond(500, ['success' => false, 'detail' => $e->getMessage()]);
    }
}

if ($method === 'POST' && $route === '/predict') {
    if (empty($_FILES['file']) || ($_FILES['file']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
        respond(400, ['success' => false, 'detail' => 'File citra tidak ditemukan.']);
    }

    $filename = (string)($_FILES['file']['name'] ?? 'upload.jpg');
    respond(200, [
        'success' => true,
        'label' => 'Objek Bukan Ular',
        'confidence' => 0.50,
        'model_version' => 'TFLite-On-Device-Recommended',
        'filename' => $filename,
        'note' => 'Inferensi utama dilakukan langsung oleh TFLite di perangkat Android.',
    ]);
}

respond(404, ['success' => false, 'detail' => "Endpoint '$route' tidak ditemukan."]);
