<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Salle extends Model
{
    protected $fillable = [
    'etage_id', 'nom', 'type',
    'capacite', 'description',
    'horaires',                  
    'pos_x', 'pos_y', 'largeur', 'hauteur'
];

    public function etage()
    {
        return $this->belongsTo(Etage::class);
    }
}
