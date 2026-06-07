<?php
namespace App\Http\Controllers;

use App\Models\Bloc;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class BlocController extends Controller
{
    // ─── GET tous les blocs ─────────────────────────────────
    public function index()
    {
        return response()->json(
            Bloc::all()->map(fn($b) => $this->formatBloc($b))
        );
    }

    // ─── GET un bloc + ses étages ───────────────────────────
    public function show($id)
    {
        $bloc = Bloc::with('etages')->findOrFail($id);
        return response()->json($this->formatBloc($bloc));
    }

    // ─── GET étages d'un bloc ───────────────────────────────
    public function etages($id)
    {
        $etages = Bloc::findOrFail($id)
            ->etages()
            ->orderBy('numero')
            ->with('salles')
            ->get()
            ->map(function ($etage) {
                return [
                    'id'         => $etage->id,
                    'numero'     => $etage->numero,
                    'nom'        => $etage->nom,
                    'plan_image' => $etage->plan_image
                                    ? asset('storage/' . $etage->plan_image)
                                    : null,
                    'salles'     => $etage->salles,
                ];
            });

        return response()->json($etages);
    }

    // ─── POST créer bloc ────────────────────────────────────
    public function store(Request $request)
    {
        $request->validate([
            'nom'       => 'required|string',
            'latitude'  => 'required|numeric',
            'longitude' => 'required|numeric',
        ]);

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('blocs', 'public');
        }

        $bloc = Bloc::create([
            'nom'       => $request->nom,
            'image'     => $imagePath,
            'latitude'  => $request->latitude,
            'longitude' => $request->longitude,
        ]);

        return response()->json($this->formatBloc($bloc), 201);
    }

    // ─── PUT update bloc ────────────────────────────────────
    public function update(Request $request, $id)
    {
        $bloc = Bloc::findOrFail($id);

        if ($request->hasFile('image')) {
            if ($bloc->image) {
                Storage::disk('public')->delete($bloc->image);
            }
            $bloc->image = $request->file('image')->store('blocs', 'public');
            $bloc->save();
        }

        $bloc->update($request->except('image'));
        return response()->json($this->formatBloc($bloc));
    }

    // ─── DELETE ─────────────────────────────────────────────
    public function destroy($id)
    {
        $bloc = Bloc::findOrFail($id);
        if ($bloc->image) {
            Storage::disk('public')->delete($bloc->image);
        }
        $bloc->delete();
        return response()->json(['message' => 'Bloc supprimé']);
    }

    // ─── HELPER ─────────────────────────────────────────────
    private function formatBloc($bloc)
    {
        $data = $bloc->toArray();
        $data['image'] = $bloc->image
            ? asset('storage/' . $bloc->image)
            : null;
        return $data;
    }
}