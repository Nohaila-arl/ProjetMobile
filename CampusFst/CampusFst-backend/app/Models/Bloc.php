<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Bloc extends Model
{
    protected $fillable = [
        'nom', 'image', 'latitude', 'longitude'
    ];

    public function etages()
    {
        return $this->hasMany(Etage::class)->orderBy('numero');
    }

    public function lieu()
{
        return $this->belongsTo(Lieu::class);
  }
}
