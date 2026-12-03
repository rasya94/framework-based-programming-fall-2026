<?php
$bulan = [1 => 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
$tanggal = static function (string $date) use ($bulan): string {
    [$y, $m, $d] = explode('-', $date);
    return (int) $d . ' ' . $bulan[(int) $m] . ' ' . $y;
};
$rupiah = static fn ($n): string => $n > 0 ? 'Rp' . number_format($n, 0, ',', '.') : 'Gratis';

$categories = [
    ['icon' => 'bi-mic', 'name' => 'Seminar & Workshop'],
    ['icon' => 'bi-music-note-beamed', 'name' => 'Konser & Pertunjukan'],
    ['icon' => 'bi-mortarboard', 'name' => 'Pendidikan'],
    ['icon' => 'bi-shop', 'name' => 'Festival & Pameran'],
    ['icon' => 'bi-people', 'name' => 'Komunitas'],
];
$steps = [
    ['icon' => 'bi-search', 'title' => 'Cari Event', 'text' => 'Jelajahi dan temukan event yang kamu inginkan.'],
    ['icon' => 'bi-ticket-perforated', 'title' => 'Pilih Tiket', 'text' => 'Pilih kategori tiket dan jumlah pembelian.'],
    ['icon' => 'bi-person-vcard', 'title' => 'Checkout', 'text' => 'Isi data pemesan dan konfirmasi pesanan.'],
    ['icon' => 'bi-credit-card', 'title' => 'Pembayaran', 'text' => 'Bayar lewat Virtual Account, QRIS, e-wallet, atau transfer bank.'],
    ['icon' => 'bi-shield-check', 'title' => 'Verifikasi', 'text' => 'Pembayaran diverifikasi otomatis oleh sistem.'],
    ['icon' => 'bi-qr-code', 'title' => 'Terima E-Ticket', 'text' => 'E-ticket dengan QR Code siap di akun dan email kamu.'],
];
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>TIKETIN – Pesan Tiket Event Online</title>
    <meta name="description" content="Cari event, pesan tiket, bayar online, dan terima e-ticket QR Code dalam hitungan menit.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="<?= base_url('assets/css/home.css') ?>">
</head>
<body>

<nav class="navbar navbar-expand-lg bg-white sticky-top border-bottom">
    <div class="container">
        <a class="navbar-brand brand" href="<?= base_url('/') ?>"><img src="<?= base_url('assets/svg/logo-blue.svg') ?>" alt="" class="brand-logo"> TIKETIN</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#nav" aria-controls="nav" aria-expanded="false" aria-label="Buka menu">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="nav">
            <ul class="navbar-nav mx-auto">
                <li class="nav-item"><a class="nav-link" href="#event">Event</a></li>
                <li class="nav-item"><a class="nav-link" href="#kategori">Kategori</a></li>
                <li class="nav-item"><a class="nav-link" href="#cara-pesan">Cara Pesan</a></li>
                <li class="nav-item"><a class="nav-link" href="#organizer">Untuk Penyelenggara</a></li>
            </ul>
            <div class="d-flex gap-2">
                <a href="<?= base_url('login') ?>" class="btn btn-outline-brand">Masuk</a>
                <a href="<?= base_url('register') ?>" class="btn btn-brand">Daftar</a>
            </div>
        </div>
    </div>
</nav>

<header class="hero">
    <div class="container">
        <div class="row align-items-center g-5">
            <div class="col-lg-6">
                <span class="badge-soft mb-4"><i class="bi bi-lightning-charge-fill"></i> Pesan cepat, e-ticket langsung jadi</span>
                <h1 class="display-5 fw-bold mb-3">Temukan event favoritmu, pesan dalam hitungan menit.</h1>
                <p class="lead text-white-75 mb-4">Seminar, konser, festival, hingga acara komunitas. Bayar online dan terima e-ticket ber-QR Code tanpa antrian!</p>

                <form class="search-box mt-5" action="<?= base_url('events') ?>" method="get" role="search">
                    <label for="q" class="visually-hidden">Cari event</label>
                    <i class="bi bi-search text-muted"></i>
                    <input id="q" name="q" type="search" class="form-control border-0 shadow-none" placeholder="Cari event, artis, atau lokasi...">
                    <label for="category" class="visually-hidden">Kategori</label>
                    <select id="category" name="category" class="form-select border-0 shadow-none d-none d-md-block">
                        <option value="">Semua kategori</option>
                        <?php foreach ($categories as $c): ?>
                            <option><?= esc($c['name']) ?></option>
                        <?php endforeach ?>
                    </select>
                    <button class="btn btn-accent px-4" type="submit">Cari</button>
                </form>
            </div>
            <div class="col-lg-6 d-none d-lg-block">
                <img src="<?= base_url('assets/images/Hero.jpg') ?>" alt="Penampilan teater di atas panggung" class="hero-img">

            </div>
        </div>
    </div>
</header>

<section id="kategori" class="py-6">
    <div class="container">
        <h2 class="section-title">Jelajahi Kategori</h2>
        <div class="row g-3 row-cols-2 row-cols-md-3 row-cols-lg-5">
            <?php foreach ($categories as $c): ?>
                <div class="col">
                    <a href="<?= base_url('events?category=' . urlencode($c['name'])) ?>" class="category-card">
                        <i class="bi <?= $c['icon'] ?>"></i>
                        <span><?= esc($c['name']) ?></span>
                    </a>
                </div>
            <?php endforeach ?>
        </div>
    </div>
</section>

<section id="event" class="py-6 bg-white">
    <div class="container">
        <div class="d-flex justify-content-between align-items-end mb-4">
            <h2 class="section-title mb-0">Event Populer</h2>
            <a href="<?= base_url('events') ?>" class="link-brand fw-semibold">Lihat semua <i class="bi bi-arrow-right"></i></a>
        </div>
        <div class="row g-4 row-cols-1 row-cols-sm-2 row-cols-lg-4">
            <?php foreach ($events as $e): ?>
                <div class="col">
                    <article class="event-card h-100">
                        <?php if ($e['poster']): ?>
                            <img src="<?= base_url($e['poster']) ?>" alt="Poster <?= esc($e['event_name']) ?>" class="event-poster">
                        <?php else: ?>
                            <div class="ph event-poster"><i class="bi bi-image"></i><span>Poster</span></div>
                        <?php endif ?>
                        <div class="p-3 d-flex flex-column flex-grow-1">
                            <span class="event-cat"><?= esc($e['category']) ?></span>
                            <h3 class="h6 fw-bold mt-1 mb-2">
                                <a href="<?= base_url('events/' . $e['slug']) ?>" class="stretched-link text-reset text-decoration-none"><?= esc($e['event_name']) ?></a>
                            </h3>
                            <p class="small text-muted mb-1"><i class="bi bi-calendar-event"></i> <?= $tanggal($e['event_date']) ?> · <?= esc($e['start_time']) ?> WIB</p>
                            <p class="small text-muted mb-3"><i class="bi bi-geo-alt"></i> <?= esc($e['venue']) ?></p>
                            <p class="mt-auto mb-0"><span class="small text-muted">Mulai</span> <strong class="price"><?= $rupiah($e['min_price']) ?></strong></p>
                        </div>
                    </article>
                </div>
            <?php endforeach ?>
        </div>
    </div>
</section>

<section id="cara-pesan" class="py-6">
    <div class="container">
        <h2 class="section-title text-center">Cara Pesan Tiket</h2>
        <p class="text-center text-muted mb-5">Enam langkah dari mencari event sampai e-ticket siap dipakai.</p>
        <ol class="row g-4 row-cols-1 row-cols-sm-2 row-cols-lg-3 list-unstyled">
            <?php foreach ($steps as $i => $s): ?>
                <li class="col">
                    <div class="step-card h-100">
                        <span class="step-num"><?= $i + 1 ?></span>
                        <i class="bi <?= $s['icon'] ?> step-icon"></i>
                        <h3 class="h6 fw-bold"><?= $s['title'] ?></h3>
                        <p class="small text-muted mb-0"><?= $s['text'] ?></p>
                    </div>
                </li>
            <?php endforeach ?>
        </ol>
    </div>
</section>

<section id="organizer" class="py-6">
    <div class="container">
        <div class="cta">
            <div class="row align-items-center g-4">
                <div class="col-lg-8">
                    <h2 class="fw-bold mb-2">Punya event? Jual tiketnya di TIKETIN.</h2>
                    <p class="mb-0 text-white-75">Atur kategori tiket, kuota, dan periode penjualan. Pantau penjualan, peserta, dan check-in QR Code dari satu dashboard.</p>
                </div>
                <div class="col-lg-4 text-lg-end">
                    <a href="<?= base_url('register') ?>" class="btn btn-accent btn-lg">Mulai Jadi Penyelenggara</a>
                </div>
            </div>
        </div>
    </div>
</section>

<footer class="footer py-6">
    <div class="container">
        <div class="row g-4">
            <div class="col-md-5">
                <a class="brand text-white text-decoration-none fs-4" href="<?= base_url('/') ?>"><img src="<?= base_url('assets/svg/logo-white.svg') ?>" alt="" class="brand-logo"> TIKETIN</a>
                <p class="mt-2 small text-white-50">Platform pemesanan dan pengelolaan tiket digital yang mudah, aman, dan transparan.</p>
            </div>
            <div class="col-6 col-md-3">
                <h3 class="h6 text-white">Jelajahi</h3>
                <ul class="list-unstyled small">
                    <li><a href="<?= base_url('events') ?>">Semua Event</a></li>
                    <li><a href="#kategori">Kategori</a></li>
                    <li><a href="#cara-pesan">Cara Pesan</a></li>
                </ul>
            </div>
            <div class="col-6 col-md-4">
                <h3 class="h6 text-white">Akun</h3>
                <ul class="list-unstyled small">
                    <li><a href="<?= base_url('login') ?>">Masuk</a></li>
                    <li><a href="<?= base_url('register') ?>">Daftar</a></li>
                </ul>
            </div>
        </div>
        <hr class="border-secondary">
        <p class="small text-white-50 mb-0">&copy; <?= date('Y') ?> TIKETIN. All rights reserved.</p>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
