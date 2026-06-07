<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Lieu extends Model
{
    protected $table = 'lieux';

    protected $fillable = [
        'nom', 'type', 'description',
        'latitude', 'longitude',
        'icon', 'image', 'horaires',
        'parent_id'
    ];

    public function parent()
    {
        return $this->belongsTo(Lieu::class, 'parent_id');
    }

    public function enfants()
    {
        return $this->hasMany(Lieu::class, 'parent_id');
    }

    public function blocs()
    {
        return $this->hasMany(Bloc::class);
    }
}
