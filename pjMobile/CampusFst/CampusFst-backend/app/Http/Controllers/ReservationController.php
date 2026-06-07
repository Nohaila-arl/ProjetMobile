<?php
namespace App\Http\Controllers;
use App\Models\Reservation;
use Illuminate\Http\Request;

class ReservationController extends Controller {

    // POST /api/reservations
    public function store(Request $request) {
        $request->validate([
            'type_document' => 'required|in:attestation_scolarite,carte_etudiant,convention_stage,demande_stage,attestation_reussite,releve_notes,diplome',
            'filiere'       => 'nullable|in:DEUST,LST,MST,Cycle_Ingenieur',
            'annee'         => 'nullable|string',
            'type_stage'    => 'nullable|in:PFA,PFE',
            'semestre'      => 'nullable|string',
            'commentaire'   => 'nullable|string|max:500',
        ]);

        $reservation = Reservation::create([
            'user_id'       => auth()->id(),
            'type_document' => $request->type_document,
            'filiere'       => $request->filiere,
            'annee'         => $request->annee,
            'type_stage'    => $request->type_stage,
            'semestre'      => $request->semestre,
            'commentaire'   => $request->commentaire,
            'statut'        => 'en_attente',
        ]);

        return response()->json([
            'message'     => 'Réservation envoyée avec succès',
            'reservation' => $reservation
        ], 201);
    }

    // GET /api/reservations/{id}
    public function show($id) {
        $reservation = Reservation::with('user')->find($id);
        if (!$reservation) {
            return response()->json(['message' => 'Réservation non trouvée'], 404);
        }

        $user = auth()->user();
        if (!$user->isAdmin() && $reservation->user_id !== $user->id) {
            return response()->json(['message' => 'Non autorisé'], 403);
        }

        return response()->json($reservation);
    }

    // GET /api/reservations/mes
    public function mesReservations() {
        $reservations = Reservation::where('user_id', auth()->id())
                                   ->orderBy('created_at', 'desc')
                                   ->get();
        return response()->json($reservations);
    }

    // GET /api/reservations (admin)
    public function index() {
        if (!auth()->user()->isAdmin()) {
            return response()->json(['message' => 'Accès réservé aux administrateurs'], 403);
        }

        $reservations = Reservation::with('user')
                                   ->orderBy('created_at', 'desc')
                                   ->get();
        return response()->json($reservations);
    }

    // PUT /api/reservations/{id}/statut (admin)
    public function changerStatut(Request $request, $id) {
        if (!auth()->user()->isAdmin()) {
            return response()->json(['message' => 'Accès réservé aux administrateurs'], 403);
        }

        $request->validate([
            'statut'        => 'required|in:en_attente,en_cours,termine',
            'date_retrait'  => 'nullable|date',
            'message_admin' => 'nullable|string|max:500',
        ]);

        $reservation = Reservation::find($id);
        if (!$reservation) {
            return response()->json(['message' => 'Réservation non trouvée'], 404);
        }

        $reservation->statut        = $request->statut;
        $reservation->date_retrait  = $request->date_retrait;
        $reservation->message_admin = $request->message_admin;
        $reservation->save();

        return response()->json([
            'message'     => 'Statut mis à jour',
            'reservation' => $reservation
        ]);
    }
}