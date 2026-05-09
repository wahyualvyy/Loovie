<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\UserLocation;
use Illuminate\Http\Request;

class UserLocationController extends Controller
{
    public function __construct()
    {
        $this->middleware('auth:sanctum');
    }

    public function index()
    {
        return response()->json(auth()->user()->locations()->orderBy('recorded_at', 'desc')->get());
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'latitude' => 'required|numeric',
            'longitude' => 'required|numeric',
            'address' => 'nullable|string',
            'is_sharing' => 'sometimes|boolean',
            'recorded_at' => 'required|date',
        ]);

        $location = auth()->user()->locations()->create($validated);

        return response()->json($location, 201);
    }

    public function show(UserLocation $userLocation)
    {
        if ($userLocation->user_id !== auth()->id()) abort(403);
        return response()->json($userLocation);
    }

    public function update(Request $request, UserLocation $userLocation)
    {
        if ($userLocation->user_id !== auth()->id()) abort(403);

        $validated = $request->validate([
            'latitude' => 'sometimes|numeric',
            'longitude' => 'sometimes|numeric',
            'address' => 'nullable|string',
            'is_sharing' => 'sometimes|boolean',
            'recorded_at' => 'sometimes|date',
        ]);

        $userLocation->update($validated);

        return response()->json($userLocation);
    }

    public function destroy(UserLocation $userLocation)
    {
        if ($userLocation->user_id !== auth()->id()) abort(403);
        $userLocation->delete();
        return response()->json(['message' => 'Deleted successfully']);
    }

    // Return all shared locations (for other users to view)
    public function shared()
    {
        $shared = UserLocation::where('is_sharing', true)->with('user')->orderBy('recorded_at', 'desc')->get();
        return response()->json($shared);
    }
}
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class UserLocationController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
    }

    /**
     * Show the form for creating a new resource.
     */
    public function create()
    {
        //
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        //
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     */
    public function edit(string $id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        //
    }
}
