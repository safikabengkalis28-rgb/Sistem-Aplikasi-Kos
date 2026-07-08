<?php

namespace App\Http\Controllers;

use App\Models\Room;
use App\Models\Booking;
use App\Models\Payment;
use Illuminate\Http\Request;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index(Request $request)
    {
        $totalRooms = Room::count();
        $availableRooms = Room::where('status', 'tersedia')->count();
        
        $activeTenants = Booking::where('status', 'active')
            ->distinct('user_id')
            ->count('user_id');

        $currentMonth = Carbon::now()->format('Y-m');
        $paymentsThisMonth = Payment::where('billing_month', $currentMonth)
            ->where('status', 'lunas')
            ->sum('amount');

        // Revenue for the last 6 months based on billing_month
        $sixMonthsAgo = Carbon::now()->subMonths(5)->format('Y-m');
        $revenueData = Payment::where('status', 'lunas')
            ->where('billing_month', '>=', $sixMonthsAgo)
            ->select('billing_month', DB::raw('SUM(amount) as total'))
            ->groupBy('billing_month')
            ->orderBy('billing_month', 'asc')
            ->get();

        // Fill missing months with 0
        $chart = [];
        for ($i = 5; $i >= 0; $i--) {
            $month = Carbon::now()->subMonths($i)->format('Y-m');
            $found = $revenueData->firstWhere('billing_month', $month);
            $chart[] = [
                'month' => $month,
                'total' => $found ? $found->total : 0
            ];
        }

        return response()->json([
            'total_tenants' => $activeTenants,
            'total_rooms' => $totalRooms,
            'available_rooms' => $availableRooms,
            'payments_this_month' => $paymentsThisMonth,
            'revenue_chart' => $chart
        ]);
    }
}
