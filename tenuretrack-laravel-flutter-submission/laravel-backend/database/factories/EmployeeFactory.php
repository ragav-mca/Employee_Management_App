<?php

namespace Database\Factories;

use App\Models\Employee;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Employee>
 */
class EmployeeFactory extends Factory
{
    protected $model = Employee::class;

    public function definition(): array
    {
        return [
            'employee_code' => 'EMP-' . $this->faker->unique()->numberBetween(1000, 9999),
            'full_name' => $this->faker->name(),
            'email' => $this->faker->unique()->safeEmail(),
            'department' => $this->faker->randomElement(['Engineering', 'Design', 'Operations', 'Finance', 'People']),
            'role_title' => $this->faker->jobTitle(),
            'hire_date' => $this->faker->dateTimeBetween('-10 years', '-2 months')->format('Y-m-d'),
            'is_active' => true,
        ];
    }
}
