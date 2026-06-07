<?php
namespace App\Http\Controllers;

use App\Models\Lieu;
use App\Models\Bloc;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class LieuController extends Controller
{
    // ─── GET tous les lieux ─────────────────────────────────
    public function index(Request $request)
    {
        $query = Lieu::query();

        // Filtre par type (ex: ?type=amphi)
        if ($request->type) {
            $query->where('type', $request->type);
        }

        // Filtre par parent (ex: ?parent_id=1)
        if ($request->parent_id) {
            $query->where('parent_id', $request->parent_id);
        }

        $lieux = $query->get()->map(function ($lieu) {
            return $this->formatLieu($lieu);
        });

        // Ajouter les blocs pour la carte principale
        $blocs = Bloc::all()->map(function ($bloc) {
            return [
                'id'        => 'bloc_' . $bloc->id,
                'nom'       => $bloc->nom,
                'type'      => 'bloc',
                'latitude'  => $bloc->latitude,
                'longitude' => $bloc->longitude,
                'icon'      => 'building',
                'image'     => $bloc->image
                                ? asset('storage/' . $bloc->image)
                                : null,
                'bloc_id'   => $bloc->id,
                'horaires'  => null,
                'parent_id' => null,
            ];
        });

        return response()->json([
            'lieux' => $lieux,
            'blocs' => $blocs,
        ]);
    }

    // ─── GET un lieu ────────────────────────────────────────
    public function show($id)
    {
        $lieu = Lieu::with('enfants')->find($id);

        if (!$lieu) {
            return response()->json(['message' => 'Lieu non trouvé'], 404);
        }

        return response()->json($this->formatLieu($lieu));
    }

    // ─── POST ajouter lieu ──────────────────────────────────
    public function store(Request $request)
    {
        $request->validate([
            'nom'       => 'required|string|max:255',
            'type'      => 'required|string',
            'latitude'  => 'required|numeric',
            'longitude' => 'required|numeric',
        ]);

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('lieux', 'public');
        }

        $lieu = Lieu::create([
            'nom'         => $request->nom,
            'type'        => $request->type,
            'description' => $request->description,
            'latitude'    => $request->latitude,
            'longitude'   => $request->longitude,
            'icon'        => $request->icon,
            'image'       => $imagePath,
            'horaires'    => $request->horaires,
            'parent_id'   => $request->parent_id,
        ]);

        return response()->json($this->formatLieu($lieu), 201);
    }

    // ─── PUT update ─────────────────────────────────────────
    public function update(Request $request, $id)
    {
        $lieu = Lieu::findOrFail($id);

        // Remplacer image si nouvelle fournie
        if ($request->hasFile('image')) {
            // Supprimer ancienne image
            if ($lieu->image) {
                Storage::disk('public')->delete($lieu->image);
            }
            $lieu->image = $request->file('image')->store('lieux', 'public');
            $lieu->save();
        }

        $lieu->update($request->except('image'));

        return response()->json($this->formatLieu($lieu));
    }

    // ─── DELETE ─────────────────────────────────────────────
    public function destroy($id)
    {
        $lieu = Lieu::findOrFail($id);

        // Supprimer image du storage
        if ($lieu->image) {
            Storage::disk('public')->delete($lieu->image);
        }

        $lieu->delete();

        return response()->json(['message' => 'Lieu supprimé']);
    }

    // ─── GET enfants (salles d'un bâtiment) ─────────────────
    public function enfants($id)
    {
        $enfants = Lieu::where('parent_id', $id)
            ->get()
            ->map(fn($lieu) => $this->formatLieu($lieu));

        return response()->json($enfants);
    }

    // ─── HELPER : formater URL image ────────────────────────
    private function formatLieu($lieu)
    {
        $data = $lieu->toArray();

        // Convertir chemin image en URL complète
        $data['image'] = $lieu->image
            ? asset('storage/' . $lieu->image)
            : null;

        return $data;
    }
}