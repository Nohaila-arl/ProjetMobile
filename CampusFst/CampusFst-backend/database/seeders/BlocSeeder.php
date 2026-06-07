<?php
namespace Database\Seeders;

use App\Models\Bloc;
use App\Models\Etage;
use App\Models\Lieu;
use App\Models\Salle;
use Illuminate\Database\Seeder;

class BlocSeeder extends Seeder
{
    public function run(): void
    {
        // ─── PLAN en L (même pour blocs A, B, C, D) ─────────
        // 3 étages × 6 salles = 18 salles (A01→A18)
        $sallesLayoutABCD = [
            ['suffix' => '01', 'type' => 'salle',    'pos_x' => 135, 'pos_y' => 18,  'largeur' => 95, 'hauteur' => 70, 'capacite' => 40],
            ['suffix' => '02', 'type' => 'salle',    'pos_x' => 258, 'pos_y' => 18,  'largeur' => 85, 'hauteur' => 70, 'capacite' => 40],
            ['suffix' => '03', 'type' => 'salle',    'pos_x' => 358, 'pos_y' => 18,  'largeur' => 90, 'hauteur' => 70, 'capacite' => 40],
            ['suffix' => '04', 'type' => 'salle',    'pos_x' => 462, 'pos_y' => 18,  'largeur' => 88, 'hauteur' => 70, 'capacite' => 40],
            ['suffix' => '05', 'type' => 'salle',    'pos_x' => 18,  'pos_y' => 240, 'largeur' => 65, 'hauteur' => 95, 'capacite' => 40],
            ['suffix' => '06', 'type' => 'salle',    'pos_x' => 18,  'pos_y' => 118, 'largeur' => 65, 'hauteur' => 95, 'capacite' => 40],
        ];

        // ─── Salles toilette  ──────────────────
        $sallesFixesABCD = [
            ['suffix' => 'T', 'type' => 'toilette', 'pos_x' => 18, 'pos_y' => 18, 'largeur' => 100, 'hauteur' => 85, 'capacite' => null],
            
        ];

        $etagesConfig = [
            0 => 'Rez-de-chaussée',
            1 => '1er étage',
            2 => '2ème étage',
        ];

        // ─── BLOCS A, B, C, D ────────────────────────────────
        $lieux = Lieu::where('type', 'bloc')
                     ->whereIn('nom', ['Bloc A', 'Bloc B', 'Bloc C', 'Bloc D'])
                     ->orderBy('id')
                     ->get();

        foreach ($lieux as $lieu) {
            $lettre = substr($lieu->nom, -1); // A, B, C, D

            $bloc = Bloc::create([
                'lieu_id'   => $lieu->id,
                'nom'       => $lieu->nom,
                'latitude'  => $lieu->latitude,
                'longitude' => $lieu->longitude,
                'image'     => $lieu->image,
            ]);

            $salleNum = 1; // compteur global A01→A18

            foreach ($etagesConfig as $numero => $nomEtage) {
                $etage = Etage::create([
                    'bloc_id'    => $bloc->id,
                    'numero'     => $numero,
                    'nom'        => $nomEtage,
                    'plan_image' => 'plans/plan_bloc.png',
                ]);

                // Toilette et bureau
                foreach ($sallesFixesABCD as $s) {
                    Salle::create([
                        'etage_id'    => $etage->id,
                        'nom'         => "{$lettre}{$numero}-{$s['suffix']}",
                        'type'        => $s['type'],
                        'capacite'    => $s['capacite'],
                        'description' => $s['type'] === 'toilette' ? 'Toilettes' : 'Bureau',
                        'horaires'    => null,
                        'pos_x'       => $s['pos_x'],
                        'pos_y'       => $s['pos_y'],
                        'largeur'     => $s['largeur'],
                        'hauteur'     => $s['hauteur'],
                    ]);
                }

                // 6 salles par étage → numérotation globale
                foreach ($sallesLayoutABCD as $s) {
                    $numFormate = str_pad($salleNum, 2, '0', STR_PAD_LEFT);

                    Salle::create([
                        'etage_id'    => $etage->id,
                        'nom'         => "{$lettre}{$numFormate}",
                        'type'        => $s['type'],
                        'capacite'    => $s['capacite'],
                        'description' => "Salle {$lettre}{$numFormate}",
                        'horaires'    => '08:00 - 18:00',
                        'pos_x'       => $s['pos_x'],
                        'pos_y'       => $s['pos_y'],
                        'largeur'     => $s['largeur'],
                        'hauteur'     => $s['hauteur'],
                    ]);

                    $salleNum++;
                }
            }
        }

        // ─── NOUVEAU BÂTIMENT (NB) ───────────────────────────
        // 3 étages × 34 salles = NB01→NB34 par étage
        $lieuNB = Lieu::where('nom', 'like', '%Nouveau%')->first();

        if ($lieuNB) {
            $blocNB = Bloc::create([
                'lieu_id'   => $lieuNB->id,
                'nom'       => 'Nouveau Bâtiment',
                'latitude'  => $lieuNB->latitude,
                'longitude' => $lieuNB->longitude,
                'image'     => $lieuNB->image,
            ]);

            // NB a 3 étages aussi
            $etagesNB = [
                0 => 'Rez-de-chaussée',
                1 => '1er étage',
                2 => '2ème étage',
                3 => '3ème étage',
            ];

            // Positions sur plan NB (34 salles disposées en grille)
            $positionsNB = $this->genererPositionsNB(34);

            foreach ($etagesNB as $numero => $nomEtage) {
                $etage = Etage::create([
                    'bloc_id'    => $blocNB->id,
                    'numero'     => $numero,
                    'nom'        => $nomEtage,
                    'plan_image' => 'plans/plan_nb.png',
                ]);

                foreach ($positionsNB as $i => $pos) {
                    $numFormate = str_pad($i + 1, 2, '0', STR_PAD_LEFT);

                    Salle::create([
                        'etage_id'    => $etage->id,
                        'nom'         => "NB{$numFormate}",
                        'type'        => 'salle',
                        'capacite'    => 40,
                        'description' => "Salle NB{$numFormate}",
                        'horaires'    => '08:00 - 18:00',
                        'pos_x'       => $pos['x'],
                        'pos_y'       => $pos['y'],
                        'largeur'     => 70,
                        'hauteur'     => 55,
                    ]);
                }
            }
        }
    }

    // ─── Helper : générer positions grille pour NB ───────────
    private function genererPositionsNB(int $count): array
    {
        $positions = [];
        $colonnes  = 6;
        $offsetX   = 20;
        $offsetY   = 20;
        $largeur   = 70;
        $hauteur   = 55;
        $gapX      = 10;
        $gapY      = 10;

        for ($i = 0; $i < $count; $i++) {
            $col = $i % $colonnes;
            $row = intdiv($i, $colonnes);

            $positions[] = [
                'x' => $offsetX + $col * ($largeur + $gapX),
                'y' => $offsetY + $row * ($hauteur + $gapY),
            ];
        }

        return $positions;
    }
}