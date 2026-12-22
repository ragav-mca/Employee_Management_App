<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateEmployeeRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        $employeeId = $this->route('employee')?->id ?? $this->route('employee');

        return [
            'employee_code' => [
                'sometimes',
                'string',
                'max:20',
                Rule::unique('employees', 'employee_code')->ignore($employeeId),
            ],
            'full_name' => ['sometimes', 'string', 'max:120'],
            'email' => [
                'sometimes',
                'email',
                'max:160',
                Rule::unique('employees', 'email')->ignore($employeeId),
            ],
            'department' => ['sometimes', 'string', 'max:80'],
            'role_title' => ['sometimes', 'string', 'max:100'],
            'hire_date' => ['sometimes', 'date', 'before_or_equal:today'],
            'is_active' => ['sometimes', 'boolean'],
        ];
    }
}
