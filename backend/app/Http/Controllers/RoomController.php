<?php

namespace App\Http\Controllers;

use App\Models\Room;
use App\Http\Resources\RoomResource;
use Illuminate\Http\Request;

class RoomController extends Controller
{
    public function index(Request $request)
    {
        $query = Room::query();

        // If the user is a tenant, they should only see available rooms
        if ($request->user() && $request->user()->role === 'tenant') {
            $query->where('status', 'tersedia');
        } elseif ($request->has('status')) {
            $query->where('status', $request->status);
        }

        return RoomResource::collection($query->get());
    }

    public function store(Request $request)
    {
        $request->validate([
            'room_number' => 'required|string|unique:rooms,room_number',
            'type' => 'required|string',
            'price' => 'required|numeric|min:0',
            'status' => 'nullable|string|in:tersedia,terisi',
            'description' => 'nullable|string',
        ]);

        $room = Room::create([
            'room_number' => $request->room_number,
            'type' => $request->type,
            'price' => $request->price,
            'status' => $request->status ?? 'tersedia',
            'description' => $request->description,
        ]);

        return new RoomResource($room);
    }

    public function show(Room $room)
    {
        return new RoomResource($room);
    }

    public function update(Request $request, $id)
    {
        $room = Room::findOrFail($id);

        $request->validate([
            'room_number' => 'required|string|unique:rooms,room_number,' . $room->id,
            'type' => 'required|string',
            'price' => 'required|numeric|min:0',
            'status' => 'required|string|in:tersedia,terisi',
            'description' => 'nullable|string',
        ]);

        $room->update($request->all());

        return new RoomResource($room);
    }

    public function destroy($id)
    {
        try {
            $room = Room::findOrFail($id);
            $room->delete();

            return response()->json([
                'message' => 'Kamar berhasil dihapus'
            ]);
        } catch (\Illuminate\Database\QueryException $e) {
            if ($e->getCode() == "23000") { // Foreign key constraint violation
                return response()->json([
                    'message' => 'Kamar tidak bisa dihapus karena masih memiliki data booking atau pembayaran.'
                ], 400);
            }
            return response()->json(['message' => 'Gagal menghapus kamar.'], 500);
        }
    }
}
