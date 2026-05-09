<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable(['daily_note_id', 'item_name', 'quantity', 'price', 'photo_url'])]
class DailyNoteItem extends Model
{
    protected $casts = [
        'price' => 'decimal:2',
        'quantity' => 'integer',
    ];

    public function dailyNote(): BelongsTo
    {
        return $this->belongsTo(DailyNote::class);
    }

    public function getSubtotalAttribute()
    {
        return $this->quantity * $this->price;
    }
}
