<?php

namespace App\Models;

use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Employee extends Model
{
    use HasFactory;

    protected $fillable = [
        'employee_code',
        'full_name',
        'email',
        'department',
        'role_title',
        'hire_date',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'hire_date' => 'date:Y-m-d',
            'is_active' => 'boolean',
        ];
    }

    /**
     * Exact calendar years completed as a floating-point value for sorting/display.
     */
    public function getYearsOfServiceAttribute(): float
    {
        $today = CarbonImmutable::today();
        $hireDate = CarbonImmutable::parse($this->hire_date)->startOfDay();

        if ($hireDate->greaterThan($today)) {
            return 0.0;
        }

        return round($hireDate->floatDiffInYears($today), 2);
    }

    /**
     * Human-readable tenure label, e.g. "6 yrs 4 mos".
     */
    public function getTenureLabelAttribute(): string
    {
        $today = CarbonImmutable::today();
        $hireDate = CarbonImmutable::parse($this->hire_date)->startOfDay();

        if ($hireDate->greaterThan($today)) {
            return '0 mos';
        }

        $diff = $hireDate->diff($today);
        $years = $diff->y;
        $months = $diff->m;

        if ($years === 0) {
            return "{$months} " . ($months === 1 ? 'mo' : 'mos');
        }

        $yearPart = "{$years} " . ($years === 1 ? 'yr' : 'yrs');
        $monthPart = $months > 0 ? " {$months} " . ($months === 1 ? 'mo' : 'mos') : '';

        return $yearPart . $monthPart;
    }

    /**
     * Spec §2.2: Strictly more than 5 calendar years since hire_date.
     */
    public function getHasOverFiveYearsAttribute(): bool
    {
        $today = CarbonImmutable::today();
        $fiveYearAnniversary = CarbonImmutable::parse($this->hire_date)
            ->startOfDay()
            ->addYears(5);

        return $fiveYearAnniversary->lessThan($today);
    }

    /**
     * Spec §2.2: Active employee who has completed > 5 years with the organization.
     */
    public function getIsHighlightedGreenAttribute(): bool
    {
        return (bool) $this->is_active && $this->has_over_five_years;
    }
}
