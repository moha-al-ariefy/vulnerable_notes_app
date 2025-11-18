package com.example.vulnerable_notes_app

// Import necessary Android classes
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.util.Log // For logging
// FIX 1: Import FlutterFragmentActivity instead of FlutterActivity
import io.flutter.embedding.android.FlutterFragmentActivity

// No need to import WindowManager.LayoutParams if we are *not* setting FLAG_SECURE

// FIX 2: Extend FlutterFragmentActivity instead of FlutterActivity
class MainActivity : FlutterFragmentActivity() {

    private val TAG = "MainActivityDeepLink" // Tag for logging

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // VULNERABILITY #15: Allowing Screenshots
        // We *intentionally* do NOT add the following line:
        // getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);
        // This ensures screenshots *can* be taken.

        // Handle the intent that started the activity (both cold start and warm start due to singleTop)
        handleIntent(intent)
    }

    // Since launchMode is singleTop, we also need to handle intents delivered when the activity is already running
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent) // Update the activity's intent
        handleIntent(intent)
    }

    // --- VULNERABILITY #17: Insecure Deep Link Handling ---
    private fun handleIntent(intent: Intent?) {
        if (intent == null) return

        val action: String? = intent.action
        val data: Uri? = intent.data

        // Check if the intent is for viewing our custom scheme and host
        if (Intent.ACTION_VIEW == action && data != null && "vulnote" == data.scheme && "note" == data.host) {
            Log.d(TAG, "Deep link received: $data")

            // Insecurely extract query parameters without validation
            val contentParam: String? = data.getQueryParameter("content")
            val idParam: String? = data.getQueryParameter("id") // Example of another parameter

            if (contentParam != null) {
                // VULNERABILITY: Log the raw, unsanitized content directly.
                Log.w(TAG, "!!! VULNERABILITY #17 TRIGGERED !!! Received 'content' parameter via deep link: $contentParam")
            }
            if (idParam != null) {
                 Log.w(TAG, "Received 'id' parameter via deep link: $idParam")
            }

        } else {
             Log.d(TAG, "Intent received is not a specific vulnote deep link.")
        }
    }
    // --- End VULNERABILITY #17 ---

}