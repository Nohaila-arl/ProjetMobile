<?php

namespace App\Http\Controllers;

use App\Models\Event;
use App\Models\EventRegistration;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\Response;

class EventController extends Controller
{
    // GET ALL EVENTS
    public function index()
    {
        $userId = auth()->id();

        $events = Event::withCount([
            'registrations as current_participants' => fn ($q) =>
                $q->where('status', 'confirmed'),
        ])
        ->orderBy('date', 'asc')
        ->get();

        return response()->json(
            $events->map(fn ($event) => $this->formatEvent($event, $userId))
        );
    }

    // GET ONE EVENT
    public function show($id)
    {
        $event = Event::withCount([
            'registrations as current_participants' => fn ($q) =>
                $q->where('status', 'confirmed'),
        ])->find($id);

        if (!$event) {
            return response()->json(['message' => 'Événement non trouvé'], 404);
        }

        return response()->json(
            $this->formatEvent($event, auth()->id())
        );
    }

    // CREATE EVENT
    public function store(Request $request)
    {
        $request->validate([
            'title'            => 'required|string|max:255',
            'description'      => 'required|string|max:5000',
            'date'             => 'required|date',
            'location'         => 'required|string|max:255',
            'image'            => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            'max_participants' => 'required|numeric|min:1|max:10000',
        ]);

        $imagePath = null;

        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('events', 'public');
        }

        $event = Event::create([
            'title'            => $request->title,
            'description'      => $request->description,
            'date'             => $request->date,
            'location'         => $request->location,
            'image_url'        => $imagePath,
            'max_participants' => (int) $request->max_participants,
            'created_by'       => auth()->id(),
        ]);

        $event->loadCount([
            'registrations as current_participants' => fn ($q) =>
                $q->where('status', 'confirmed'),
        ]);

        return response()->json([
            'message' => 'Événement créé avec succès',
            'event'   => $this->formatEvent($event, auth()->id()),
        ], 201);
    }

    // UPDATE EVENT
    public function update(Request $request, $id)
    {
        $event = Event::find($id);

        if (!$event) {
            return response()->json(['message' => 'Événement non trouvé'], 404);
        }

        $data = $request->validate([
            'title'            => 'sometimes|required|string|max:255',
            'description'      => 'sometimes|required|string|max:5000',
            'date'             => 'sometimes|required|date',
            'location'         => 'sometimes|required|string|max:255',
            'image'            => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            'max_participants' => 'sometimes|required|numeric|min:1|max:10000',
        ]);

        if ($request->has('max_participants')) {
            $data['max_participants'] = (int) $request->max_participants;
        }

        // replace image if exists
        if ($request->hasFile('image')) {

            if ($event->image_url) {
                Storage::disk('public')->delete($event->image_url);
            }

            $data['image_url'] = $request->file('image')
                ->store('events', 'public');
        }

        $event->update($data);

        $event = Event::withCount([
            'registrations as current_participants' => fn ($q) =>
                $q->where('status', 'confirmed'),
        ])->find($id);

        return response()->json([
            'message' => 'Événement mis à jour',
            'event'   => $this->formatEvent($event, auth()->id()),
        ]);
    }

    // DELETE EVENT
    public function destroy($id)
    {
        $event = Event::find($id);

        if (!$event) {
            return response()->json(['message' => 'Événement non trouvé'], 404);
        }

        if ($event->image_url) {
            Storage::disk('public')->delete($event->image_url);
        }

        $event->delete();

        return response()->json(['message' => 'Événement supprimé']);
    }

    // REGISTER USER
    public function register($id)
    {
        $event = Event::withCount([
            'registrations as current_participants' => fn ($q) =>
                $q->where('status', 'confirmed'),
        ])->find($id);

        if (!$event) {
            return response()->json(['message' => 'Événement non trouvé'], 404);
        }

        if (($event->current_participants ?? 0) >= $event->max_participants) {
            return response()->json(['message' => 'Événement complet'], 422);
        }

        $userId = auth()->id();

        $existing = EventRegistration::where('event_id', $event->id)
            ->where('user_id', $userId)
            ->first();

        if ($existing && $existing->status === 'confirmed') {
            return response()->json(['message' => 'Déjà inscrit'], 422);
        }

        if ($existing) {
            $existing->update(['status' => 'confirmed']);
        } else {
            EventRegistration::create([
                'event_id' => $event->id,
                'user_id'  => $userId,
                'status'   => 'confirmed',
            ]);
        }

        $event = Event::withCount([
            'registrations as current_participants' => fn ($q) =>
                $q->where('status', 'confirmed'),
        ])->find($id);

        return response()->json([
            'message' => 'Inscription confirmée',
            'event'   => $this->formatEvent($event, $userId, true),
        ]);
    }

    // UNREGISTER USER
    public function unregister($id)
    {
        $event = Event::find($id);

        if (!$event) {
            return response()->json(['message' => 'Événement non trouvé'], 404);
        }

        EventRegistration::where('event_id', $event->id)
            ->where('user_id', auth()->id())
            ->delete();

        $event = Event::withCount([
            'registrations as current_participants' => fn ($q) =>
                $q->where('status', 'confirmed'),
        ])->find($id);

        return response()->json([
            'message' => 'Désinscription effectuée',
            'event'   => $this->formatEvent($event, auth()->id(), false),
        ]);
    }

    // MY REGISTRATIONS
    public function myRegistrations()
    {
        $userId = auth()->id();

        $registrations = EventRegistration::with(['event'])
            ->where('user_id', $userId)
            ->where('status', 'confirmed')
            ->get();

        return response()->json(
            $registrations->map(function ($reg) use ($userId) {
                $event = $reg->event;
                return $this->formatEvent($event, $userId, true);
            })
        );
    }

    // ADMIN: LIST REGISTRATIONS
    public function registrations($id)
    {
        $event = Event::find($id);

        if (!$event) {
            return response()->json(['message' => 'Événement non trouvé'], 404);
        }

        $regs = EventRegistration::with('user')
            ->where('event_id', $event->id)
            ->where('status', 'confirmed')
            ->get();

        return response()->json($regs);
    }

    // IMAGE (accessible via API pour Flutter Web + CORS)
    public function showImage(string $filename): Response
    {
        $safeName = basename($filename);
        $path = storage_path('app/public/events/' . $safeName);

        if (!is_file($path)) {
            abort(404);
        }

        return response()->file($path, [
            'Access-Control-Allow-Origin' => '*',
            'Cache-Control'               => 'public, max-age=3600',
        ]);
    }

    private function imagePublicUrl(?string $imagePath): ?string
    {
        if (!$imagePath) {
            return null;
        }

        $filename = basename($imagePath);

        return url('/api/events/images/' . $filename);
    }

    // FORMAT RESPONSE
    private function formatEvent(Event $event, ?int $userId = null, ?bool $isRegisteredOverride = null)
    {
        $isRegistered = $isRegisteredOverride;

        if ($isRegistered === null && $userId) {
            $isRegistered = EventRegistration::where('event_id', $event->id)
                ->where('user_id', $userId)
                ->where('status', 'confirmed')
                ->exists();
        }

        return [
            'id'                   => $event->id,
            'title'                => $event->title,
            'description'          => $event->description,
            'date'                 => $event->date,
            'location'             => $event->location,

            'image_url' => $this->imagePublicUrl($event->image_url),

            'max_participants'       => (int) $event->max_participants,
            'current_participants'   => (int) ($event->current_participants ?? 0),
            'is_full'                => (int) ($event->current_participants ?? 0) >= (int) $event->max_participants,
            'is_registered'          => (bool) $isRegistered,
        ];
    }

   
}