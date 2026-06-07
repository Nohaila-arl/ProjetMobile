<?php
namespace App\Http\Controllers;

use App\Models\Etage;
use Illuminate\Http\Request;

class EtageController extends Controller
{
    // ─── GET un étage + ses salles ──────────────────────────
    public function show($id)
    {
        $etage = Etage::with('salles')->findOrFail($id);

        return response()->json([
            'id'         => $etage->id,
            'numero'     => $etage->numero,
            'nom'        => $etage->nom,
            'plan_image' => $etage->plan_image
                            ? asset('storage/' . $etage->plan_image)
                            : null,
            'salles'     => $etage->salles,
        ]);
    }

    // ─── GET salles d'un étage ──────────────────────────────
    public function salles($id)
    {
        $salles = Etage::findOrFail($id)->salles()->get();
        return response()->json($salles);
    }

    // ─── POST créer étage ───────────────────────────────────
    public function store(Request $request)
    {
        $request->validate([
            'bloc_id' => 'required|exists:blocs,id',
            'numero'  => 'required|integer|in:0,1,2',
            'nom'     => 'required|string',
        ]);

        $planPath = null;
        if ($request->hasFile('plan_image')) {
            $planPath = $request->file('plan_image')->store('plans', 'public');
        }

        $etage = Etage::create([
            'bloc_id'    => $request->bloc_id,
            'numero'     => $request->numero,
            'nom'        => $request->nom,
            'plan_image' => $planPath,
        ]);

        return response()->json($etage, 201);
    }

    // ─── PUT update étage ───────────────────────────────────
    public function update(Request $request, $id)
    {
        $etage = Etage::findOrFail($id);

        if ($request->hasFile('plan_image')) {
            $etage->plan_image = $request->file('plan_image')
                                    ->store('plans', 'public');
            $etage->save();
        }

        $etage->update($request->except('plan_image'));
        return response()->json($etage);
    }

    // ─── DELETE ─────────────────────────────────────────────
    public function destroy($id)
    {
        Etage::findOrFail($id)->delete();
        return response()->json(['message' => 'Étage supprimé']);
    }
}