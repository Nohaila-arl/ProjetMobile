<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;

class Reservation extends Model {
    protected $fillable = [
        'user_id', 'type_document', 'filiere',
        'annee', 'type_stage', 'semestre',
        'commentaire', 'statut',
        'date_retrait', 'message_admin'
    ];

    public function user() {
        return $this->belongsTo(User::class);
    }
}