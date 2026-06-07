<?php
namespace Database\Seeders;

use App\Models\Lieu;
use Illuminate\Database\Seeder;

class LieuSeeder extends Seeder
{
    public function run(): void
    {
        // ─────────────────────────────────────────────────────
        // AMPHIS (positions basées sur photo satellite)
        // A1=centre, A2=droite, A3=haut-centre, A4=haut-gauche
        // A5=haut-milieu, A6=gauche
        // ─────────────────────────────────────────────────────
        $amphis = [
            ['nom' => 'Amphi Centrale', 'lat' => 32.29120, 'lng' => -7.95050],
            ['nom' => 'Amphi 2',        'lat' => 32.29100, 'lng' => -7.94980],
            ['nom' => 'Amphi 3',        'lat' => 32.29160, 'lng' => -7.95020],
            ['nom' => 'Amphi 4',        'lat' => 32.29180, 'lng' => -7.95080],
            ['nom' => 'Amphi 5',        'lat' => 32.29170, 'lng' => -7.95055],
            ['nom' => 'Amphi 6',        'lat' => 32.29130, 'lng' => -7.95120],
        ];

        foreach ($amphis as $amphi) {
            Lieu::create([
                'nom'       => $amphi['nom'],
                'type'      => 'amphi',
                'latitude'  => $amphi['lat'],
                'longitude' => $amphi['lng'],
                'icon'      => 'school',
                'image'     => 'amphis/amphi.jpg',
                'horaires'  => '08:00 - 18:00',
            ]);
        }

        // ─────────────────────────────────────────────────────
        // SERVICES
        // ─────────────────────────────────────────────────────
        $services = [
            [
                'nom'      => 'Scolarité',
                'lat'      => 32.29080,
                'lng'      => -7.95010,
                'icon'     => 'assignment',
                'horaires' => '08:30 - 16:30',
                'image'    => 'services/scolarite.jpg',
            ],
            [
                'nom'      => 'Bibliothèque',
                'lat'      => 32.29060,
                'lng'      => -7.95040,
                'icon'     => 'local_library',
                'horaires' => '08:00 - 18:00',
                'image'    => 'services/bibliotheque.jpg',
            ],
            [
                'nom'      => 'Buvette',
                'lat'      => 32.29200,
                'lng'      => -7.94950,
                'icon'     => 'restaurant',
                'horaires' => '08:00 - 17:00',
                'image'    => 'services/buvette.jpg',
            ],
            [
                'nom'      => 'Terrain de sport',
                'lat'      => 32.29050,
                'lng'      => -7.95150,
                'icon'     => 'sports_soccer',
                'horaires' => '08:00 - 20:00',
                'image'    => 'services/sport.jpg',
            ],
            [
                'nom'      => 'Pépinière',
                'lat'      => 32.29030,
                'lng'      => -7.95100,
                'icon'     => 'park',
                'horaires' => null,
                'image'    => 'services/pepiniere.jpg',
            ],
            [
                'nom'      => 'Administration',
                'lat'      => 32.29090,
                'lng'      => -7.95060,
                'icon'     => 'business',
                'horaires' => '08:30 - 16:30',
                'image'    => 'services/administration.jpg',
            ],
            [
                'nom'      => 'Mosquée',
                'lat'      => 32.29140,
                'lng'      => -7.95090,
                'icon'     => 'mosque',
                'horaires' => null,
                'image'    => 'services/mosquee.jpg',
            ],
        ];

        foreach ($services as $service) {
            Lieu::create([
                'nom'       => $service['nom'],
                'type'      => 'service',
                'latitude'  => $service['lat'],
                'longitude' => $service['lng'],
                'icon'      => $service['icon'],
                'image'     => $service['image'],
                'horaires'  => $service['horaires'],
            ]);
        }

        // ─────────────────────────────────────────────────────
        // BLOCS A, B, C, D
        // (positions depuis photo satellite)
        // ─────────────────────────────────────────────────────
        $blocs = [
            [
                'nom' => 'Bloc A',
                'lat' => 32.29080,
                'lng' => -7.95020,
                'image' => 'blocs/bloc_a.jpg',
            ],
            [
                'nom' => 'Bloc B',
                'lat' => 32.29110,
                'lng' => -7.94990,
                'image' => 'blocs/bloc_b.jpg',
            ],
            [
                'nom' => 'Bloc C',
                'lat' => 32.29130,
                'lng' => -7.95060,
                'image' => 'blocs/bloc_c.jpg',
            ],
            [
                'nom' => 'Bloc D',
                'lat' => 32.29060,
                'lng' => -7.95070,
                'image' => 'blocs/bloc_d.jpg',
            ],
        ];

        foreach ($blocs as $bloc) {
            Lieu::create([
                'nom'       => $bloc['nom'],
                'type'      => 'bloc',
                'latitude'  => $bloc['lat'],
                'longitude' => $bloc['lng'],
                'icon'      => 'apartment',
                'image'     => $bloc['image'],
                'horaires'  => '07:30 - 20:00',
            ]);
        }

        // ─────────────────────────────────────────────────────
        // NOUVEAU BÂTIMENT — Cycle d'ingénieur (NB)
        // ─────────────────────────────────────────────────────
        Lieu::create([
            'nom'       => "Nouveau Bâtiment - Cycle d'ingénieur",
            'type'      => 'bloc',
            'latitude'  => 32.29070,
            'longitude' => -7.95110,
            'icon'      => 'domain',
            'image'     => 'blocs/nouveau_batiment.jpg',
            'horaires'  => '07:30 - 20:00',
        ]);

        // ─────────────────────────────────────────────────────
        // CED & CFC
        // ─────────────────────────────────────────────────────
        Lieu::create([
            'nom'       => "Centre d'étude doctorale (CED)",
            'type'      => 'batiment',
            'latitude'  => 32.29045,
            'longitude' => -7.95080,
            'icon'      => 'science',
            'image'     => 'blocs/ced.jpg',
            'horaires'  => '08:00 - 17:00',
        ]);

        Lieu::create([
            'nom'       => 'Centre de formation continue (CFC)',
            'type'      => 'batiment',
            'latitude'  => 32.29040,
            'longitude' => -7.95060,
            'icon'      => 'menu_book',
            'image'     => 'blocs/cfc.jpg',
            'horaires'  => '08:00 - 17:00',
        ]);
    }
}