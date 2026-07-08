<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PaymentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'booking_id' => $this->booking_id,
            'booking' => new BookingResource($this->whenLoaded('booking')),
            'tenant_id' => $this->tenant_id,
            'tenant' => new UserResource($this->whenLoaded('tenant')),
            'amount' => $this->amount,
            'billing_month' => $this->billing_month,
            'status' => $this->status,
            'payment_proof' => $this->payment_proof ? asset('storage/' . $this->payment_proof) : null,
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
