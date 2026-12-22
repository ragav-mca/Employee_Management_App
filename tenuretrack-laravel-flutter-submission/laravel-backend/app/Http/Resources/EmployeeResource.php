<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Employee */
class EmployeeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'employee_code' => $this->employee_code,
            'full_name' => $this->full_name,
            'email' => $this->email,
            'department' => $this->department,
            'role_title' => $this->role_title,
            'hire_date' => $this->hire_date?->format('Y-m-d'),
            'is_active' => (bool) $this->is_active,
            'years_of_service' => $this->years_of_service,
            'tenure_label' => $this->tenure_label,
            'has_over_five_years' => $this->has_over_five_years,
            'is_highlighted_green' => $this->is_highlighted_green,
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
