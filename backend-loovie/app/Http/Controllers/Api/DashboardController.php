<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Transaction;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function __construct()
    {
        $this->middleware('auth:sanctum');
    }

    public function summary(Request $request)
    {
        $user = auth()->user();
        $startDate = $request->start_date ?? now()->startOfMonth()->toDateString();
        $endDate = $request->end_date ?? now()->toDateString();

        $income = $user->transactions()->where('type', 'income')->whereBetween('transaction_date', [$startDate, $endDate])->sum('amount');
        $expense = $user->transactions()->where('type', 'expense')->whereBetween('transaction_date', [$startDate, $endDate])->sum('amount');

        return response()->json([
            'income' => $income,
            'expense' => $expense,
            'balance' => $income - $expense,
        ]);
    }

    public function weeklyComparison(Request $request)
    {
        $user = auth()->user();
        $thisWeekStart = now()->startOfWeek()->toDateString();
        $lastWeekStart = now()->subWeek()->startOfWeek()->toDateString();

        $thisWeek = $user->transactions()
            ->whereDate('transaction_date', '>=', $thisWeekStart)
            ->whereDate('transaction_date', '<', date('Y-m-d', strtotime($thisWeekStart . ' +7 days')))
            ->select(DB::raw("type, SUM(amount) as total"))
            ->groupBy('type')
            ->pluck('total','type');

        $lastWeek = $user->transactions()
            ->whereDate('transaction_date', '>=', $lastWeekStart)
            ->whereDate('transaction_date', '<', date('Y-m-d', strtotime($lastWeekStart . ' +7 days')))
            ->select(DB::raw("type, SUM(amount) as total"))
            ->groupBy('type')
            ->pluck('total','type');

        return response()->json([
            'this_week' => $thisWeek,
            'last_week' => $lastWeek,
        ]);
    }

    public function categoryBreakdown(Request $request)
    {
        $user = auth()->user();

        $breakdown = $user->transactions()
            ->join('categories','categories.id','transactions.category_id')
            ->select('categories.name', DB::raw('SUM(transactions.amount) as total'))
            ->groupBy('categories.name')
            ->orderByDesc('total')
            ->get();

        return response()->json($breakdown);
    }

    public function monthlyTrend(Request $request)
    {
        $user = auth()->user();
        $months = intval($request->get('months', 6));

        $trend = $user->transactions()
            ->select(DB::raw("DATE_TRUNC('month', transaction_date) as month, SUM(amount) as total"))
            ->groupBy('month')
            ->orderBy('month')
            ->limit($months)
            ->get();

        return response()->json($trend);
    }
}
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    //
}
