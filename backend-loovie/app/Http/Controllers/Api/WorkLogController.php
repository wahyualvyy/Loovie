<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\WorkLog;
use Illuminate\Http\Request;

class WorkLogController extends Controller
{
    public function index(Request $request)
    {
        $query = auth()->user()->workLogs();

        if ($request->has('from_date')) {
            $query->whereDate('start_time', '>=', $request->from_date);
        }

        if ($request->has('to_date')) {
            $query->whereDate('start_time', '<=', $request->to_date);
        }

        return response()->json([
            'data' => $query->orderBy('start_time', 'desc')->get()
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'description' => 'required|string|max:255',
            'project' => 'nullable|string|max:255',
            'start_time' => 'required|date_format:Y-m-d H:i:s',
            'end_time' => 'nullable|date_format:Y-m-d H:i:s|after:start_time',
        ]);

        $workLog = auth()->user()->workLogs()->create($validated);

        return response()->json(['data' => $workLog], 201);
    }

    public function show(WorkLog $log)
    {
        if ($log->user_id !== auth()->id())
            abort(403);
        return response()->json(['data' => $log]);
    }

    public function update(Request $request, WorkLog $log)
    {
        if ($log->user_id !== auth()->id())
            abort(403);

        $validated = $request->validate([
            'description' => 'sometimes|string|max:255',
            'project' => 'nullable|string|max:255',
            'start_time' => 'sometimes|date_format:Y-m-d H:i:s',
            'end_time' => 'nullable|date_format:Y-m-d H:i:s',
        ]);

        $log->update($validated);

        return response()->json(['data' => $log]);
    }

    public function destroy(WorkLog $log)
    {
        if ($log->user_id !== auth()->id())
            abort(403);
        $log->delete();

        return response()->json(['message' => 'Deleted successfully']);
    }

    public function weeklySummary(Request $request)
    {
        $user = auth()->user();
        $weekStart = $request->week_start ?? now()->startOfWeek()->toDateString();

        $logs = $user->workLogs()
            ->whereDate('start_time', '>=', $weekStart)
            ->whereDate('start_time', '<', date('Y-m-d', strtotime($weekStart . ' +7 days')))
            ->get();

        $totalMinutes = 0;
        foreach ($logs as $log) {
            if ($log->end_time) {
                $totalMinutes += $log->end_time->diffInMinutes($log->start_time);
            }
        }

        return response()->json([
            'data' => [
                'total_minutes' => $totalMinutes,
                'total_hours' => round($totalMinutes / 60, 2),
                'logs' => $logs,
            ]
        ]);
    }
}
