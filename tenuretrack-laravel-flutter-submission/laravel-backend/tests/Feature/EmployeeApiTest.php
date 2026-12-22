<?php

namespace Tests\Feature;

use App\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_highlights_only_active_employees_with_over_five_years_tenure(): void
    {
        $today = CarbonImmutable::today();

        // 1. Active + 5 years and 1 day -> MUST be highlighted green
        $activeVeteran = Employee::factory()->create([
            'employee_code' => 'EMP-2001',
            'hire_date' => $today->subYears(5)->subDay()->toDateString(),
            'is_active' => true,
        ]);

        // 2. Active + exactly 5 years -> MUST NOT be highlighted green (strictly > 5)
        $exactFiveYears = Employee::factory()->create([
            'employee_code' => 'EMP-2002',
            'hire_date' => $today->subYears(5)->toDateString(),
            'is_active' => true,
        ]);

        // 3. Inactive + 8 years -> MUST NOT be highlighted green
        $inactiveVeteran = Employee::factory()->create([
            'employee_code' => 'EMP-2003',
            'hire_date' => $today->subYears(8)->toDateString(),
            'is_active' => false,
        ]);

        // 4. Active + 2 years -> MUST NOT be highlighted green
        $activeRecent = Employee::factory()->create([
            'employee_code' => 'EMP-2004',
            'hire_date' => $today->subYears(2)->toDateString(),
            'is_active' => true,
        ]);

        $response = $this->getJson('/api/employees');

        $response->assertOk()
            ->assertJsonPath('meta.total', 4)
            ->assertJsonPath('meta.active_count', 3)
            ->assertJsonPath('meta.highlighted_green_count', 1);

        $rows = collect($response->json('data'))->keyBy('id');

        $this->assertTrue($rows[$activeVeteran->id]['is_highlighted_green']);
        $this->assertFalse($rows[$exactFiveYears->id]['is_highlighted_green']);
        $this->assertFalse($rows[$inactiveVeteran->id]['is_highlighted_green']);
        $this->assertFalse($rows[$activeRecent->id]['is_highlighted_green']);
    }

    public function test_can_create_and_toggle_employee_active_status(): void
    {
        $hireDate = CarbonImmutable::today()->subYears(6)->toDateString();

        $createResponse = $this->postJson('/api/employees', [
            'employee_code' => 'EMP-3001',
            'full_name' => 'Jordan Avery',
            'email' => 'jordan.avery@tenuretrack.io',
            'department' => 'Engineering',
            'role_title' => 'Staff Engineer',
            'hire_date' => $hireDate,
            'is_active' => true,
        ]);

        $createResponse->assertCreated()
            ->assertJsonPath('data.is_highlighted_green', true);

        $id = $createResponse->json('data.id');

        $updateResponse = $this->patchJson("/api/employees/{$id}", [
            'is_active' => false,
        ]);

        $updateResponse->assertOk()
            ->assertJsonPath('data.is_active', false)
            ->assertJsonPath('data.is_highlighted_green', false);
    }
}
