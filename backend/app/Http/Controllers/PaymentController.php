<?php

namespace App\Http\Controllers;

use App\Models\Payment;
use App\Models\Booking;
use App\Http\Resources\PaymentResource;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Carbon\Carbon;

class PaymentController extends Controller
{
    public function index(Request $request)
    {
        $query = Payment::with(['booking.room', 'tenant']);

        if ($request->user()->role === 'tenant') {
            $query->where('tenant_id', $request->user()->id);
        }

        return PaymentResource::collection($query->get());
    }

    public function uploadProof(Request $request, $id)
    {
        $payment = Payment::findOrFail($id);

        // Ensure only the owner (tenant) can upload proof
        if ($request->user()->role !== 'admin' && $payment->tenant_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Unauthorized to update this payment.'
            ], 403);
        }

        $request->validate([
            'payment_proof' => 'required|image|mimes:jpeg,png,jpg,gif|max:4096',
        ]);

        if ($request->file('payment_proof')) {
            // Delete old proof if exists
            if ($payment->payment_proof) {
                Storage::disk('public')->delete($payment->payment_proof);
            }

            $path = $request->file('payment_proof')->store('proofs', 'public');
            $payment->update([
                'payment_proof' => $path
            ]);
        }

        return new PaymentResource($payment->load(['booking.room', 'tenant']));
    }

    public function verifyPayment(Request $request, $id)
    {
        $payment = Payment::findOrFail($id);
        
        if ($payment->status === 'lunas') {
            return response()->json([
                'message' => 'Pembayaran ini sudah lunas.'
            ], 422);
        }

        $payment->update([
            'status' => 'lunas'
        ]);

        return new PaymentResource($payment->load(['booking.room', 'tenant']));
    }

    public function generateMonthlyBills(Request $request)
    {
        // Find all active bookings
        $activeBookings = Booking::where('status', 'active')->with('room')->get();
        $generatedCount = 0;
        $currentMonth = Carbon::now()->format('Y-m');

        foreach ($activeBookings as $booking) {
            // Check if bill already exists for this booking, tenant, and month
            $exists = Payment::where('booking_id', $booking->id)
                ->where('tenant_id', $booking->user_id)
                ->where('billing_month', $currentMonth)
                ->exists();

            if (!$exists) {
                Payment::create([
                    'booking_id' => $booking->id,
                    'tenant_id' => $booking->user_id,
                    'amount' => $booking->room->price,
                    'billing_month' => $currentMonth,
                    'status' => 'belum_lunas',
                ]);
                $generatedCount++;
            }
        }

        return response()->json([
            'message' => 'Tagihan bulanan berhasil digenerate.',
            'generated_bills_count' => $generatedCount,
            'billing_month' => $currentMonth
        ]);
    }
}
