<?php

namespace App\Controllers;

class Home extends BaseController
{
    public function index(): string
    {
        // shortcut: sample data until the events/ticket_categories tables are wired to models
        $events = [
            ['event_name' => 'Music Fest 2026', 'slug' => 'music-fest-2026', 'category' => 'Konser', 'event_date' => '2026-12-20', 'start_time' => '19:00', 'venue' => 'Stadion Gelora, Surabaya', 'min_price' => 75000, 'poster' => 'assets/images/temp events/folk music-1.jpg'],
            ['event_name' => 'Workshop UI/UX untuk Pemula', 'slug' => 'workshop-uiux-pemula', 'category' => 'Seminar & Workshop', 'event_date' => '2026-12-14', 'start_time' => '09:00', 'venue' => 'Gedung Robotika ITS, Surabaya', 'min_price' => 50000, 'poster' => 'assets/images/temp events/workshop-1.jpg'],
            ['event_name' => 'Festival Kuliner Nusantara', 'slug' => 'festival-kuliner-nusantara', 'category' => 'Festival & Pameran', 'event_date' => '2027-01-10', 'start_time' => '10:00', 'venue' => 'Grand City Convex, Surabaya', 'min_price' => 25000, 'poster' => 'assets/images/temp events/food-1.jpg'],
            ['event_name' => 'Tech Talk: AI di Dunia Kerja', 'slug' => 'tech-talk-ai', 'category' => 'Pendidikan', 'event_date' => '2027-01-18', 'start_time' => '13:00', 'venue' => 'Online & Auditorium Kampus', 'min_price' => 0, 'poster' => 'assets/images/temp events/tech talk-1.jpg'],
        ];

        return view('home', ['events' => $events]);
    }
}
