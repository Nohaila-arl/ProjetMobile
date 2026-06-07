<?php
namespace App\Http\Controllers;

use App\Models\Salle;
use Illuminate\Http\Request;

class SalleController extends Controller
{
    // ─── GET toutes les salles ──────────────────────────────
    public function index(Request $request)
    {
        $query = Salle::with('etage.bloc');

        if ($request->etage_id) {
            $query->where('etage_id', $request->etage_id);
        }

        if ($request->type) {
            $query->where('type', $request->type);
        }

        return response()->json($query->get());
    }

    // ─── GET une salle ──────────────────────────────────────
    public function show($id)
    {
        return response()->json(
            Salle::with('etage.bloc')->findOrFail($id)
        );
    }

    // ─── POST créer salle ───────────────────────────────────
    public function store(Request $request)
    {
        $request->validate([
            'etage_id' => 'required|exists:etages,id',
            'nom'      => 'required|string',
            'pos_x'    => 'required|numeric',
            'pos_y'    => 'required|numeric',
            'largeur'  => 'required|numeric',
            'hauteur'  => 'required|numeric',
        ]);
// store() → remplace par :
$salle = Salle::create([
    'etage_id'    => $request->etage_id,
    'nom'         => $request->nom,
    'type'        => $request->type ?? 'salle',
    'capacite'    => $request->capacite,
    'description' => $request->description,
    'horaires'    => $request->horaires,
    'pos_x'       => $request->pos_x,
    'pos_y'       => $request->pos_y,
    'largeur'     => $request->largeur,
    'hauteur'     => $request->hauteur,
]);

        return response()->json($salle, 201);
    }

    // ─── PUT update salle ───────────────────────────────────
    public function update(Request $request, $id)
    {
        $salle = Salle::findOrFail($id);
        $salle->update($request->all());
        return response()->json($salle);
    }

    // ─── DELETE ─────────────────────────────────────────────
    public function destroy($id)
    {
        Salle::findOrFail($id)->delete();
        return response()->json(['message' => 'Salle supprimée']);
    }
}