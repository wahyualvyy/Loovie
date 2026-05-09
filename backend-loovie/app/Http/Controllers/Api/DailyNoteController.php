<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DailyNote;
use App\Models\DailyNoteItem;
use Illuminate\Http\Request;

class DailyNoteController extends Controller
{
    public function __construct()
    {
        $this->middleware('auth:sanctum');
    }

    public function index(Request $request)
    {
        $query = auth()->user()->dailyNotes();

        if ($request->has('from_date')) {
            $query->whereDate('note_date', '>=', $request->from_date);
        }

        if ($request->has('to_date')) {
            $query->whereDate('note_date', '<=', $request->to_date);
        }

        return response()->json(
            $query->with('items')->orderBy('note_date', 'desc')->get()
        );
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'description' => 'nullable|string',
            'note_date' => 'required|date',
            'items' => 'nullable|array',
            'items.*.item_name' => 'required|string',
            'items.*.quantity' => 'required|integer|min:1',
            'items.*.price' => 'required|numeric|min:0.01',
        ]);

        $note = auth()->user()->dailyNotes()->create([
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'note_date' => $validated['note_date'],
        ]);

        if (isset($validated['items'])) {
            foreach ($validated['items'] as $item) {
                DailyNoteItem::create([
                    'daily_note_id' => $note->id,
                    'item_name' => $item['item_name'],
                    'quantity' => $item['quantity'],
                    'price' => $item['price'],
                ]);
            }
        }

        return response()->json($note->load('items'), 201);
    }

    public function show(DailyNote $note)
    {
        if ($note->user_id !== auth()->id()) {
            abort(403);
        }

        return response()->json($note->load('items'));
    }

    public function update(Request $request, DailyNote $note)
    {
        if ($note->user_id !== auth()->id()) {
            abort(403);
        }

        $validated = $request->validate([
            'title' => 'sometimes|string|max:255',
            'description' => 'nullable|string',
            'note_date' => 'sometimes|date',
        ]);

        $note->update($validated);

        return response()->json($note->load('items'));
    }

    public function destroy(DailyNote $note)
    {
        if ($note->user_id !== auth()->id()) {
            abort(403);
        }

        $note->delete();

        return response()->json(['message' => 'Deleted successfully']);
    }
}
