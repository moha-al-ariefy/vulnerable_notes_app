package com.example.vulnerable_notes_app

import android.app.Activity // <-- THE FIX: Changed from AppCompatActivity
import android.os.Bundle
import android.widget.TextView

// --- THE FIX: We extend the basic "Activity" class ---
class AdminSettingsActivity : Activity() { 
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // A simple text view to confirm the activity was launched
        val textView = TextView(this)
        textView.text = "SECRET ADMIN SETTINGS ACCESSED! (Vulnerability #6 Exploited)"
        setContentView(textView)
    }
}