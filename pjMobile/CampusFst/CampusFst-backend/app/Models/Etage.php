<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Etage extends Model
{
    protected $fillable = [
        'bloc_id', 'numero', 'nom', 'plan_image'
    ];

    public function bloc()
    {
        return $this->belongsTo(Bloc::class);
    }

    public function salles()
    {
        return $this->hasMany(Salle::class);
    }
}