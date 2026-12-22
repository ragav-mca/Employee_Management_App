<?php

namespace Database\Seeders;

use App\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;

class EmployeeSeeder extends Seeder
{
    public function run(): void
    {
        $today = CarbonImmutable::today();

        $employees = [
            [
                'employee_code' => 'EMP-1001',
                'full_name' => 'Elena Rostova',
                'email' => 'elena.rostova@tenuretrack.io',
                'department' => 'Engineering',
                'role_title' => 'Principal Systems Architect',
                'hire_date' => $today->subYears(8)->subMonths(3)->toDateString(),
                'is_active' => true,
            ],
            [
                'employee_code' => 'EMP-1002',
                'full_name' => 'Marcus Vance',
                'email' => 'marcus.vance@tenuretrack.io',
                'department' => 'Operations',
                'role_title' => 'Director of Field Operations',
                'hire_date' => $today->subYears(6)->subMonths(7)->toDateString(),
                'is_active' => true,
            ],
            [
                'employee_code' => 'EMP-1003',
                'full_name' => 'Priya Nair',
                'email' => 'priya.nair@tenuretrack.io',
                'department' => 'Design',
                'role_title' => 'Staff Product Designer',
                'hire_date' => $today->subYears(5)->subDays(12)->toDateString(),
                'is_active' => true,
            ],
            [
                'employee_code' => 'EMP-1004',
                'full_name' => 'David Kim',
                'email' => 'david.kim@tenuretrack.io',
                'department' => 'Finance',
                'role_title' => 'Senior Financial Controller',
                'hire_date' => $today->subYears(7)->subMonths(1)->toDateString(),
                'is_active' => false, // > 5 years, but INACTIVE -> NOT highlighted green
            ],
            [
                'employee_code' => 'EMP-1005',
                'full_name' => 'Hannah Lindqvist',
                'email' => 'hannah.lindqvist@tenuretrack.io',
                'department' => 'People',
                'role_title' => 'People Operations Lead',
                'hire_date' => $today->subYears(5)->toDateString(), // Exact 5-year anniversary -> NOT strictly > 5 yrs
                'is_active' => true,
            ],
            [
                'employee_code' => 'EMP-1006',
                'full_name' => 'Mateo Silva',
                'email' => 'mateo.silva@tenuretrack.io',
                'department' => 'Engineering',
                'role_title' => 'Senior Backend Engineer',
                'hire_date' => $today->subYears(3)->subMonths(5)->toDateString(),
                'is_active' => true,
            ],
            [
                'employee_code' => 'EMP-1007',
                'full_name' => 'Amara Okafor',
                'email' => 'amara.okafor@tenuretrack.io',
                'department' => 'Design',
                'role_title' => 'UX Researcher',
                'hire_date' => $today->subYears(2)->subMonths(2)->toDateString(),
                'is_active' => true,
            ],
            [
                'employee_code' => 'EMP-1008',
                'full_name' => 'Liam Gallagher',
                'email' => 'liam.gallagher@tenuretrack.io',
                'department' => 'Engineering',
                'role_title' => 'Mobile Engineer',
                'hire_date' => $today->subMonths(9)->toDateString(),
                'is_active' => true,
            ],
            [
                'employee_code' => 'EMP-1009',
                'full_name' => 'Claire Dubois',
                'email' => 'claire.dubois@tenuretrack.io',
                'department' => 'Operations',
                'role_title' => 'Logistics Coordinator',
                'hire_date' => $today->subYears(4)->subMonths(10)->toDateString(),
                'is_active' => false,
            ],
            [
                'employee_code' => 'EMP-1010',
                'full_name' => 'Tariq Al-Mansoor',
                'email' => 'tariq.mansoor@tenuretrack.io',
                'department' => 'Finance',
                'role_title' => 'VP of Treasury',
                'hire_date' => $today->subYears(9)->subMonths(2)->toDateString(),
                'is_active' => true,
            ],
        ];

        foreach ($employees as $record) {
            Employee::updateOrCreate(
                ['employee_code' => $record['employee_code']],
                $record
            );
        }
    }
}
