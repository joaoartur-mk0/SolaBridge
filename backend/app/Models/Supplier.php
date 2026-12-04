<?php

namespace App\Models;

use App\Models\Scopes\TenantScope;
use Illuminate\Database\Eloquent\Model;

class Supplier extends Model
{
    protected $table = 'suppliers';

    protected $fillable = [
        'tenant_id',
        'tipo_pessoa',
        'documento',
        'nome',
        'email',
        'telefone',
        'active',
    ];

    protected function casts(): array
    {
        return [
            'active' => 'boolean',
        ];
    }

    protected static function booted()
    {
        static::addGlobalScope(new TenantScope);
    }

    public function tenant()
    {
        return $this->belongsTo(Tenant::class, 'tenant_id');
    }

    public function titulos()
    {
        return $this->hasMany(TituloFinanceiro::class);
    }

    public function lancamento()
    {
        return $this->hasMany(Lancamento::class);
    }
}
