<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use App\Models\Room;
use App\Http\Resources\BookingResource;
use Illuminate\Http\Request;

class BookingController extends Controller
{
    public function index(Request $request)
    {
        $query = Booking::with(['user', 'room']);

        if ($request->user()->role === 'tenant') {
            $query->where('user_id', $request->user()->id);
        }

        return BookingResource::collection($query->get());
    }

    public function store(Request $request)
    {
        $request->validate([
            'room_id' => 'required|exists:rooms,id',
            'start_date' => 'required|date',
            'duration_months' => 'required|integer|min:1',
        ]);

        $room = Room::findOrFail($request->room_id);

        if ($room->status !== 'tersedia') {
            return response()->json([
                'message' => 'Kamar tidak tersedia untuk dibooking.'
            ], 422);
        }

        $booking = Booking::create([
            'user_id' => $request->user()->id,
            'room_id' => $request->room_id,
            'start_date' => $request->start_date,
            'duration_months' => $request->duration_months,
            'status' => 'pending',
        ]);

        // Automatically mark the room as occupied/reserved
        $room->update(['status' => 'terisi']);

        return new BookingResource($booking->load(['user', 'room']));
    }

    public function confirm(Request $request, $id)
    {
        $booking = Booking::findOrFail($id);

        if ($booking->status !== 'pending') {
            return response()->json([
                'message' => 'Booking ini sudah tidak berstatus pending.'
            ], 422);
        }

        $booking->update(['status' => 'active']);

        // Auto-generate the first month's bill
        $currentMonth = \Carbon\Carbon::now()->format('Y-m');
        \App\Models\Payment::firstOrCreate([
            'booking_id' => $booking->id,
            'tenant_id' => $booking->user_id,
            'billing_month' => $currentMonth,
        ], [
            'amount' => $booking->room->price,
            'status' => 'belum_lunas',
        ]);

        return new BookingResource($booking->load(['user', 'room']));
    }

    public function reject(Request $request, $id)
    {
        $booking = Booking::findOrFail($id);

        if ($booking->status !== 'pending') {
            return response()->json([
                'message' => 'Booking ini sudah tidak berstatus pending.'
            ], 422);
        }

        $booking->update(['status' => 'rejected']);

        // Set the room status back to available
        $room = Room::findOrFail($booking->room_id);
        $room->update(['status' => 'tersedia']);

        return new BookingResource($booking->load(['user', 'room']));
    }
}
